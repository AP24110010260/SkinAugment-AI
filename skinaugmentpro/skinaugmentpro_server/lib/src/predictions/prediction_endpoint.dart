import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'inference_client.dart';

const String _privateStorageId = 'private';

/// Protected endpoint managing prediction requests, consent-controlled private
/// photo storage, user-isolated prediction history, and safe deletion.
class PredictionEndpoint extends Endpoint {
  /// Replaceable in automated tests to stub the FastAPI inference service.
  static InferenceClient Function() inferenceClientFactory =
      () => InferenceClient();

  InferenceClient get _inferenceClient => inferenceClientFactory();

  @override
  bool get requireLogin => true;

  String _requireUserId(Session session) {
    final userId = session.authenticated?.userIdentifier;
    if (userId == null || userId.isEmpty) {
      throw PredictionApiException(
        message: 'Authentication required.',
        statusCode: 401,
      );
    }
    return userId;
  }

  String _safePathSegment(String raw) =>
      raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

  /// Runs a prediction through the protected FastAPI EfficientNet-B0 service.
  ///
  /// Only stores the uploaded photo (and optional Grad-CAM overlay) in private
  /// storage when [consentToSavePhoto] is explicitly true.
  Future<PredictionResponse> predict(
    Session session, {
    required ByteData imageBytes,
    required bool includeGradcam,
    required bool consentToSavePhoto,
  }) async {
    final userId = _requireUserId(session);
    final validated = validateUploadedImageBytes(imageBytes);

    final result = await _inferenceClient.predict(
      session,
      image: validated,
      includeGradcam: includeGradcam,
    );

    final now = DateTime.now().toUtc();
    String? storedOriginalPath;
    String? storedHeatmapPath;
    String? storedMime;

    if (consentToSavePhoto) {
      final safeUser = _safePathSegment(userId);
      final fileId = const Uuid().v4();
      final candidateOriginal =
          'predictions/$safeUser/$fileId.${validated.extension}';
      try {
        await session.storage.storeFile(
          storageId: _privateStorageId,
          path: candidateOriginal,
          byteData: ByteData.sublistView(validated.bytes),
        );
        storedOriginalPath = candidateOriginal;
        storedMime = validated.mimeType;

        if (includeGradcam && result.heatmapPngBase64 != null) {
          final heatmapBytes = base64Decode(result.heatmapPngBase64!);
          final candidateHeatmap = 'predictions/$safeUser/$fileId-gradcam.png';
          await session.storage.storeFile(
            storageId: _privateStorageId,
            path: candidateHeatmap,
            byteData: ByteData.sublistView(heatmapBytes),
          );
          storedHeatmapPath = candidateHeatmap;
        }
      } catch (error) {
        session.log(
          'Private storage upload failed: ${error.runtimeType}',
          level: LogLevel.error,
        );
        // Clean up any partial file so no orphan remains.
        if (storedOriginalPath != null) {
          try {
            await session.storage.deleteFile(
              storageId: _privateStorageId,
              path: storedOriginalPath,
            );
          } catch (_) {}
        }
        storedOriginalPath = null;
        storedHeatmapPath = null;
        storedMime = null;
        throw PredictionApiException(
          message: 'Prediction succeeded, but saving your photo failed. No photo was retained.',
          statusCode: 500,
        );
      }
    }

    final record = PredictionRecord(
      userId: userId,
      predictedLabel: result.predictedLabel,
      confidence: result.confidence,
      scoreAcne: result.scores['acne']!,
      scoreBlackheads: result.scores['blackheads']!,
      scoreDarkSpots: result.scores['dark spots']!,
      scorePores: result.scores['pores']!,
      scoreWrinkles: result.scores['wrinkles']!,
      createdAt: now,
      consentToSavePhoto: consentToSavePhoto && storedOriginalPath != null,
      originalImagePath: storedOriginalPath,
      heatmapImagePath: storedHeatmapPath,
      originalMimeType: storedMime,
      targetLayer: result.targetLayer,
    );

    final inserted = await PredictionRecord.db.insertRow(session, record);

    return PredictionResponse(
      recordId: inserted.id,
      predictedLabel: inserted.predictedLabel,
      confidence: inserted.confidence,
      scoreAcne: inserted.scoreAcne,
      scoreBlackheads: inserted.scoreBlackheads,
      scoreDarkSpots: inserted.scoreDarkSpots,
      scorePores: inserted.scorePores,
      scoreWrinkles: inserted.scoreWrinkles,
      classNames: List<String>.from(kSkinAugmentClassNames),
      savedToHistory: inserted.id != null,
      consentToSavePhoto: inserted.consentToSavePhoto,
      hasStoredPhoto: inserted.originalImagePath != null,
      hasGradcam: result.heatmapPngBase64 != null,
      heatmapPngBase64: result.heatmapPngBase64,
      rawHeatmapPngBase64: result.rawHeatmapPngBase64,
      heatmapExplanation: result.heatmapExplanation,
      targetLayer: result.targetLayer,
      disclaimer: result.disclaimer,
      createdAt: inserted.createdAt,
    );
  }

  /// Ephemeral classification used by Augmentation Lab ("Classify this").
  /// Never writes to PostgreSQL History and never stores any photo or heatmap.
  Future<PredictionResponse> classifyTransient(
    Session session, {
    required ByteData imageBytes,
  }) async {
    _requireUserId(session);
    final validated = validateUploadedImageBytes(imageBytes);
    final result = await _inferenceClient.predict(
      session,
      image: validated,
      includeGradcam: false,
    );

    return PredictionResponse(
      recordId: null,
      predictedLabel: result.predictedLabel,
      confidence: result.confidence,
      scoreAcne: result.scores['acne']!,
      scoreBlackheads: result.scores['blackheads']!,
      scoreDarkSpots: result.scores['dark spots']!,
      scorePores: result.scores['pores']!,
      scoreWrinkles: result.scores['wrinkles']!,
      classNames: List<String>.from(kSkinAugmentClassNames),
      savedToHistory: false,
      consentToSavePhoto: false,
      hasStoredPhoto: false,
      hasGradcam: false,
      heatmapPngBase64: null,
      rawHeatmapPngBase64: null,
      heatmapExplanation: null,
      targetLayer: null,
      disclaimer: result.disclaimer,
      createdAt: DateTime.now().toUtc(),
    );
  }

  /// Generates labelled skincare photo augmentations through FastAPI using the
  /// unmodified augmentation.py. Does not save photos or write History rows.
  Future<AugmentationResponse> augment(
    Session session, {
    required ByteData imageBytes,
    required int count,
  }) async {
    _requireUserId(session);
    final validated = validateUploadedImageBytes(imageBytes);
    if (count < 1 || count > 8) {
      throw PredictionApiException(
        message: 'Variation count must be between 1 and 8.',
        statusCode: 400,
      );
    }
    return _inferenceClient.augment(
      session,
      image: validated,
      count: count,
    );
  }

  /// Lists ONLY the authenticated user's own prediction records, newest first.
  Future<List<PredictionRecord>> listHistory(Session session) async {
    final userId = _requireUserId(session);
    return PredictionRecord.db.find(
      session,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.createdAt.desc(),
      limit: 100,
    );
  }

  /// Retrieves a private stored photo ('original' or 'heatmap') for a record
  /// owned strictly by the authenticated user. Never exposes public URLs.
  Future<StoredImagePayload> getRecordImage(
    Session session, {
    required int recordId,
    required String kind,
  }) async {
    final userId = _requireUserId(session);
    if (kind != 'original' && kind != 'heatmap') {
      throw PredictionApiException(
        message: 'Invalid image kind.',
        statusCode: 400,
      );
    }
    final record = await PredictionRecord.db.findById(session, recordId);
    if (record == null || record.userId != userId) {
      throw PredictionApiException(
        message: 'Prediction record not found.',
        statusCode: 404,
      );
    }
    final path = kind == 'original'
        ? record.originalImagePath
        : record.heatmapImagePath;
    if (path == null || path.isEmpty) {
      throw PredictionApiException(
        message: 'No stored image available for this record.',
        statusCode: 404,
      );
    }
    ByteData data;
    try {
      data = await session.storage.retrieveFile(
        storageId: _privateStorageId,
        path: path,
      );
    } catch (_) {
      throw PredictionApiException(
        message: 'Stored image could not be found.',
        statusCode: 404,
      );
    }
    final mime = kind == 'heatmap'
        ? 'image/png'
        : (record.originalMimeType ?? 'image/jpeg');
    return StoredImagePayload(bytes: data, mimeType: mime);
  }

  /// Deletes a single prediction record owned by the authenticated user and
  /// removes any associated private storage files first.
  Future<bool> deleteRecord(
    Session session, {
    required int recordId,
  }) async {
    final userId = _requireUserId(session);
    final record = await PredictionRecord.db.findById(session, recordId);
    if (record == null || record.userId != userId) {
      return false;
    }

    final fileErrors = await _deleteAssociatedFiles(session, record);
    if (fileErrors > 0) {
      throw PredictionApiException(
        message:
            'Could not remove stored image files safely. Please retry deleting this record.',
        statusCode: 500,
      );
    }

    await PredictionRecord.db.deleteRow(session, record);
    return true;
  }

  /// Deletes all prediction records and associated private files for the
  /// authenticated user.
  Future<DeleteHistoryResult> deleteAllHistory(Session session) async {
    final userId = _requireUserId(session);
    final records = await PredictionRecord.db.find(
      session,
      where: (t) => t.userId.equals(userId),
    );
    var deleted = 0;
    var failedFiles = 0;
    for (final record in records) {
      final errs = await _deleteAssociatedFiles(session, record);
      if (errs > 0) {
        failedFiles += errs;
        continue;
      }
      await PredictionRecord.db.deleteRow(session, record);
      deleted++;
    }
    return DeleteHistoryResult(
      deletedRecords: deleted,
      failedFileDeletions: failedFiles,
    );
  }

  Future<int> _deleteAssociatedFiles(
    Session session,
    PredictionRecord record,
  ) async {
    var errors = 0;
    for (final path in [record.originalImagePath, record.heatmapImagePath]) {
      if (path == null || path.isEmpty) continue;
      try {
        await session.storage.deleteFile(
          storageId: _privateStorageId,
          path: path,
        );
      } catch (error) {
        session.log(
          'Failed to delete private file for record ${record.id}: ${error.runtimeType}',
          level: LogLevel.error,
        );
        errors++;
      }
    }
    return errors;
  }
}
