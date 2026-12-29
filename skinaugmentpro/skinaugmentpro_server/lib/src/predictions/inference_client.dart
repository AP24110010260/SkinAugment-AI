import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Exact class order from model.py and checkpoint['classes'].
const List<String> kSkinAugmentClassNames = [
  'acne',
  'blackheads',
  'dark spots',
  'pores',
  'wrinkles',
];

const String kMedicalDisclaimer =
    'SkinAugment AI is an image classification and research tool. '
    'It does not provide medical diagnosis or treatment recommendations.';

const int kMaxUploadBytes = 10 * 1024 * 1024; // 10 MiB

class ValidatedImage {
  const ValidatedImage({
    required this.bytes,
    required this.mimeType,
    required this.extension,
  });

  final Uint8List bytes;
  final String mimeType;
  final String extension;
}

class InferenceResult {
  const InferenceResult({
    required this.predictedLabel,
    required this.confidence,
    required this.scores,
    required this.disclaimer,
    this.heatmapPngBase64,
    this.rawHeatmapPngBase64,
    this.heatmapExplanation,
    this.targetLayer,
  });

  final String predictedLabel;
  final double confidence;
  final Map<String, double> scores;
  final String disclaimer;
  final String? heatmapPngBase64;
  final String? rawHeatmapPngBase64;
  final String? heatmapExplanation;
  final String? targetLayer;
}

/// Validates uploaded image bytes using magic-byte signatures (not client MIME).
ValidatedImage validateUploadedImageBytes(ByteData data) {
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  if (bytes.isEmpty) {
    throw PredictionApiException(
      message: 'Please choose a non-empty JPG or PNG image.',
      statusCode: 400,
    );
  }
  if (bytes.length > kMaxUploadBytes) {
    throw PredictionApiException(
      message: 'Image must be smaller than 10 MB.',
      statusCode: 413,
    );
  }

  final isJpeg =
      bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;
  final isPng =
      bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A;

  if (isJpeg) {
    return ValidatedImage(
      bytes: bytes,
      mimeType: 'image/jpeg',
      extension: 'jpg',
    );
  }
  if (isPng) {
    return ValidatedImage(
      bytes: bytes,
      mimeType: 'image/png',
      extension: 'png',
    );
  }
  throw PredictionApiException(
    message: 'Only valid JPG and PNG images are supported.',
    statusCode: 400,
  );
}

/// Server-to-server client calling the protected FastAPI PyTorch service.
/// The model URL and secret NEVER leave the Serverpod backend.
class InferenceClient {
  InferenceClient({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  static String? _resolveApiKey(Session session) {
    final fromPasswords = session.passwords['inferenceApiKey']?.trim();
    if (fromPasswords != null && fromPasswords.isNotEmpty) {
      return fromPasswords;
    }
    final fromEnv = Platform.environment['INFERENCE_API_KEY']?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) {
      return fromEnv;
    }
    return null;
  }

  static String? _resolveServiceUrl(Session session) {
    final fromEnv = Platform.environment['INFERENCE_SERVICE_URL']?.trim();
    if (fromEnv != null && fromEnv.isNotEmpty) {
      return fromEnv.replaceAll(RegExp(r'/+$'), '');
    }
    final fromPasswords = session.passwords['inferenceServiceUrl']?.trim();
    if (fromPasswords != null && fromPasswords.isNotEmpty) {
      return fromPasswords.replaceAll(RegExp(r'/+$'), '');
    }
    if (session.serverpod.runMode == 'development' ||
        session.serverpod.runMode == 'test') {
      return 'http://127.0.0.1:8000';
    }
    return null;
  }

  Future<InferenceResult> predict(
    Session session, {
    required ValidatedImage image,
    required bool includeGradcam,
  }) async {
    final baseUrl = _resolveServiceUrl(session);
    final apiKey = _resolveApiKey(session);
    if (baseUrl == null || apiKey == null) {
      session.log(
        'Inference service URL or API key is not configured.',
        level: LogLevel.error,
      );
      throw PredictionApiException(
        message: 'Prediction service is not configured yet.',
        statusCode: 503,
      );
    }

    final endpointPath = includeGradcam ? '/gradcam' : '/predict';
    final uri = Uri.parse('$baseUrl$endpointPath');
    final request = http.MultipartRequest('POST', uri)
      ..headers['X-API-Key'] = apiKey
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          image.bytes,
          filename: 'upload.${image.extension}',
          contentType: MediaType.parse(image.mimeType),
        ),
      );

    http.StreamedResponse streamed;
    try {
      streamed = await _httpClient
          .send(request)
          .timeout(const Duration(seconds: 60));
    } catch (error) {
      session.log(
        'Failed to reach inference service ($endpointPath): ${error.runtimeType}',
        level: LogLevel.error,
      );
      throw PredictionApiException(
        message: 'Could not reach the prediction service. Please try again.',
        statusCode: 502,
      );
    }

    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200) {
      session.log(
        'Inference service returned HTTP ${streamed.statusCode} on $endpointPath.',
        level: LogLevel.warning,
      );
      final safeMessage = switch (streamed.statusCode) {
        400 => 'Invalid or unsupported image file.',
        413 => 'Image is too large. Please upload an image under 10 MB.',
        401 || 403 => 'Prediction service authentication failed.',
        503 => 'Model service is temporarily unavailable. Please retry.',
        _ => 'Prediction failed. Please try again.',
      };
      throw PredictionApiException(
        message: safeMessage,
        statusCode: streamed.statusCode,
      );
    }

    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw PredictionApiException(
        message: 'Unexpected response from prediction service.',
        statusCode: 502,
      );
    }

    final rawClasses = decoded['class_names'];
    if (rawClasses is! List ||
        rawClasses.length != kSkinAugmentClassNames.length) {
      throw PredictionApiException(
        message: 'Prediction service returned unexpected classes.',
        statusCode: 502,
      );
    }
    for (var i = 0; i < kSkinAugmentClassNames.length; i++) {
      if (rawClasses[i] != kSkinAugmentClassNames[i]) {
        throw PredictionApiException(
          message: 'Prediction service class order mismatch.',
          statusCode: 502,
        );
      }
    }

    final rawScores = decoded['scores'];
    if (rawScores is! Map) {
      throw PredictionApiException(
        message: 'Prediction service returned invalid scores.',
        statusCode: 502,
      );
    }
    final scores = <String, double>{};
    for (final name in kSkinAugmentClassNames) {
      final value = rawScores[name];
      if (value is! num) {
        throw PredictionApiException(
          message: 'Prediction service omitted score for $name.',
          statusCode: 502,
        );
      }
      scores[name] = value.toDouble();
    }

    final label = decoded['predicted_label'];
    final confidence = decoded['confidence'];
    if (label is! String ||
        !kSkinAugmentClassNames.contains(label) ||
        confidence is! num) {
      throw PredictionApiException(
        message: 'Prediction service returned malformed prediction.',
        statusCode: 502,
      );
    }

    return InferenceResult(
      predictedLabel: label,
      confidence: confidence.toDouble(),
      scores: scores,
      disclaimer: (decoded['disclaimer'] is String)
          ? decoded['disclaimer'] as String
          : kMedicalDisclaimer,
      heatmapPngBase64: decoded['heatmap_png_base64'] as String?,
      rawHeatmapPngBase64: decoded['raw_heatmap_png_base64'] as String?,
      heatmapExplanation: decoded['heatmap_explanation'] as String?,
      targetLayer: decoded['target_layer'] as String?,
    );
  }

  /// Calls the protected FastAPI /augment endpoint (using unmodified augmentation.py).
  Future<AugmentationResponse> augment(
    Session session, {
    required ValidatedImage image,
    required int count,
  }) async {
    if (count < 1 || count > 8) {
      throw PredictionApiException(
        message: 'Variation count must be between 1 and 8.',
        statusCode: 400,
      );
    }

    final baseUrl = _resolveServiceUrl(session);
    final apiKey = _resolveApiKey(session);
    if (baseUrl == null || apiKey == null) {
      session.log(
        'Inference service URL or API key is not configured.',
        level: LogLevel.error,
      );
      throw PredictionApiException(
        message: 'Augmentation service is not configured yet.',
        statusCode: 503,
      );
    }

    final uri = Uri.parse('$baseUrl/augment');
    final request = http.MultipartRequest('POST', uri)
      ..headers['X-API-Key'] = apiKey
      ..fields['count'] = count.toString()
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          image.bytes,
          filename: 'upload.${image.extension}',
          contentType: MediaType.parse(image.mimeType),
        ),
      );

    http.StreamedResponse streamed;
    try {
      streamed = await _httpClient
          .send(request)
          .timeout(const Duration(seconds: 60));
    } catch (error) {
      session.log(
        'Failed to reach inference service (/augment): ${error.runtimeType}',
        level: LogLevel.error,
      );
      throw PredictionApiException(
        message: 'Could not reach the augmentation service. Please try again.',
        statusCode: 502,
      );
    }

    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200) {
      session.log(
        'Inference service returned HTTP ${streamed.statusCode} on /augment.',
        level: LogLevel.warning,
      );
      final safeMessage = switch (streamed.statusCode) {
        400 => 'Invalid image or variation count.',
        413 => 'Image is too large. Please upload an image under 10 MB.',
        401 || 403 => 'Augmentation service authentication failed.',
        503 => 'Model service is temporarily unavailable. Please retry.',
        _ => 'Augmentation failed. Please try again.',
      };
      throw PredictionApiException(
        message: safeMessage,
        statusCode: streamed.statusCode,
      );
    }

    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw PredictionApiException(
        message: 'Unexpected response from augmentation service.',
        statusCode: 502,
      );
    }

    final rawVariations = decoded['variations'];
    final origSize = decoded['original_size'];
    final outSize = decoded['output_size'];
    if (rawVariations is! List ||
        origSize is! List ||
        origSize.length != 2 ||
        outSize is! List ||
        outSize.length != 2 ||
        decoded['original_base64'] is! String) {
      throw PredictionApiException(
        message: 'Augmentation service returned malformed output.',
        statusCode: 502,
      );
    }

    final variations = <AugmentedVariation>[];
    for (final item in rawVariations) {
      if (item is! Map<String, dynamic> ||
          item['index'] is! int ||
          item['image_base64'] is! String ||
          item['mime_type'] is! String ||
          item['labels'] is! List) {
        throw PredictionApiException(
          message: 'Augmentation service returned invalid variation item.',
          statusCode: 502,
        );
      }
      variations.add(
        AugmentedVariation(
          index: item['index'] as int,
          imageBase64: item['image_base64'] as String,
          mimeType: item['mime_type'] as String,
          labels: (item['labels'] as List).map((e) => e.toString()).toList(),
        ),
      );
    }

    return AugmentationResponse(
      originalBase64: decoded['original_base64'] as String,
      originalMimeType: (decoded['original_mime_type'] as String?) ?? 'image/jpeg',
      originalWidth: (origSize[0] as num).toInt(),
      originalHeight: (origSize[1] as num).toInt(),
      outputWidth: (outSize[0] as num).toInt(),
      outputHeight: (outSize[1] as num).toInt(),
      variations: variations,
    );
  }
}
