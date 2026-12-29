import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:skinaugmentpro_server/src/generated/protocol.dart';
import 'package:skinaugmentpro_server/src/predictions/inference_client.dart';
import 'package:skinaugmentpro_server/src/predictions/prediction_endpoint.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

class _StubInferenceClient extends InferenceClient {
  @override
  Future<InferenceResult> predict(
    Session session, {
    required ValidatedImage image,
    required bool includeGradcam,
  }) async {
    final tinyPng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );
    return InferenceResult(
      predictedLabel: 'pores',
      confidence: 0.72,
      scores: const {
        'acne': 0.10,
        'blackheads': 0.08,
        'dark spots': 0.05,
        'pores': 0.72,
        'wrinkles': 0.05,
      },
      disclaimer: kMedicalDisclaimer,
      heatmapPngBase64: includeGradcam ? base64Encode(tinyPng) : null,
      heatmapExplanation: includeGradcam ? 'Stubbed Grad-CAM for unit test' : null,
      targetLayer: includeGradcam ? 'features.8' : null,
    );
  }

  @override
  Future<AugmentationResponse> augment(
    Session session, {
    required ValidatedImage image,
    required int count,
  }) async {
    return AugmentationResponse(
      originalBase64: base64Encode(image.bytes),
      originalMimeType: image.mimeType,
      originalWidth: 640,
      originalHeight: 480,
      outputWidth: 640,
      outputHeight: 480,
      variations: List.generate(
        count,
        (i) => AugmentedVariation(
          index: i + 1,
          imageBase64: base64Encode(image.bytes),
          mimeType: 'image/jpeg',
          labels: ['Rotation +1.0°', 'Brightness 1.05x'],
        ),
      ),
    );
  }
}

ByteData _sampleJpegBytes() => ByteData.sublistView(
  Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46]),
);

void main() {
  withServerpod('Given Prediction endpoint', (sessionBuilder, endpoints) {
    setUp(() {
      PredictionEndpoint.inferenceClientFactory = () => _StubInferenceClient();
    });

    tearDown(() {
      PredictionEndpoint.inferenceClientFactory = () => InferenceClient();
    });

    test('rejects unauthenticated access to all endpoints', () async {
      await expectLater(
        () => endpoints.prediction.listHistory(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        () => endpoints.prediction.predict(
          sessionBuilder,
          imageBytes: _sampleJpegBytes(),
          includeGradcam: false,
          consentToSavePhoto: false,
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        () => endpoints.prediction.deleteAllHistory(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('rejects invalid non-image bytes even when authenticated', () async {
      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-a', {}),
      );
      final badBytes = ByteData.sublistView(
        Uint8List.fromList(utf8.encode('not a real image')),
      );
      await expectLater(
        () => endpoints.prediction.predict(
          userA,
          imageBytes: badBytes,
          includeGradcam: false,
          consentToSavePhoto: false,
        ),
        throwsA(isA<PredictionApiException>()),
      );
    });

    test('consent=false saves metadata only and retains no photo', () async {
      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-a', {}),
      );
      final res = await endpoints.prediction.predict(
        userA,
        imageBytes: _sampleJpegBytes(),
        includeGradcam: true,
        consentToSavePhoto: false,
      );
      expect(res.savedToHistory, isTrue);
      expect(res.consentToSavePhoto, isFalse);
      expect(res.hasStoredPhoto, isFalse);
      expect(
        res.classNames,
        equals(['acne', 'blackheads', 'dark spots', 'pores', 'wrinkles']),
      );
      expect(res.hasGradcam, isTrue);

      await expectLater(
        () => endpoints.prediction.getRecordImage(
          userA,
          recordId: res.recordId!,
          kind: 'original',
        ),
        throwsA(isA<PredictionApiException>()),
      );
    });

    test('consent=true stores privately, enforces user isolation, and deletes cleanly',
        () async {
      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-a', {}),
      );
      final userB = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-b', {}),
      );

      final resA = await endpoints.prediction.predict(
        userA,
        imageBytes: _sampleJpegBytes(),
        includeGradcam: true,
        consentToSavePhoto: true,
      );
      expect(resA.hasStoredPhoto, isTrue);
      expect(resA.consentToSavePhoto, isTrue);

      // User A can retrieve original and heatmap from private storage.
      final origImg = await endpoints.prediction.getRecordImage(
        userA,
        recordId: resA.recordId!,
        kind: 'original',
      );
      expect(origImg.mimeType, equals('image/jpeg'));
      expect(origImg.bytes.lengthInBytes, equals(_sampleJpegBytes().lengthInBytes));

      final heatImg = await endpoints.prediction.getRecordImage(
        userA,
        recordId: resA.recordId!,
        kind: 'heatmap',
      );
      expect(heatImg.mimeType, equals('image/png'));
      expect(heatImg.bytes.lengthInBytes, greaterThan(0));

      // User B CANNOT see, fetch, or delete User A's record.
      final historyB = await endpoints.prediction.listHistory(userB);
      expect(historyB, isEmpty);

      await expectLater(
        () => endpoints.prediction.getRecordImage(
          userB,
          recordId: resA.recordId!,
          kind: 'original',
        ),
        throwsA(isA<PredictionApiException>()),
      );

      final deletedByB = await endpoints.prediction.deleteRecord(
        userB,
        recordId: resA.recordId!,
      );
      expect(deletedByB, isFalse);

      // User A deletes record; DB row and stored image are both gone.
      final deletedByA = await endpoints.prediction.deleteRecord(
        userA,
        recordId: resA.recordId!,
      );
      expect(deletedByA, isTrue);
      expect(await endpoints.prediction.listHistory(userA), isEmpty);
      await expectLater(
        () => endpoints.prediction.getRecordImage(
          userA,
          recordId: resA.recordId!,
          kind: 'original',
        ),
        throwsA(isA<PredictionApiException>()),
      );
    });

    test('deleteAllHistory removes only the authenticated user records', () async {
      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-a', {}),
      );
      final userB = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-b', {}),
      );

      await endpoints.prediction.predict(
        userA,
        imageBytes: _sampleJpegBytes(),
        includeGradcam: false,
        consentToSavePhoto: true,
      );
      await endpoints.prediction.predict(
        userA,
        imageBytes: _sampleJpegBytes(),
        includeGradcam: false,
        consentToSavePhoto: false,
      );
      await endpoints.prediction.predict(
        userB,
        imageBytes: _sampleJpegBytes(),
        includeGradcam: false,
        consentToSavePhoto: true,
      );

      final result = await endpoints.prediction.deleteAllHistory(userA);
      expect(result.deletedRecords, equals(2));
      expect(result.failedFileDeletions, equals(0));
      expect(await endpoints.prediction.listHistory(userA), isEmpty);
      expect((await endpoints.prediction.listHistory(userB)).length, equals(1));
    });

    test('classifyTransient never writes to History or private storage', () async {
      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-a', {}),
      );
      final res = await endpoints.prediction.classifyTransient(
        userA,
        imageBytes: _sampleJpegBytes(),
      );
      expect(res.savedToHistory, isFalse);
      expect(res.recordId, isNull);
      expect(res.hasStoredPhoto, isFalse);
      expect(res.consentToSavePhoto, isFalse);
      expect(
        res.classNames,
        equals(['acne', 'blackheads', 'dark spots', 'pores', 'wrinkles']),
      );
      expect(await endpoints.prediction.listHistory(userA), isEmpty);
    });

    test('augment enforces auth, validates count bounds, and saves nothing',
        () async {
      await expectLater(
        () => endpoints.prediction.augment(
          sessionBuilder,
          imageBytes: _sampleJpegBytes(),
          count: 4,
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );

      final userA = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo('user-a', {}),
      );
      await expectLater(
        () => endpoints.prediction.augment(
          userA,
          imageBytes: _sampleJpegBytes(),
          count: 9,
        ),
        throwsA(isA<PredictionApiException>()),
      );

      final aug = await endpoints.prediction.augment(
        userA,
        imageBytes: _sampleJpegBytes(),
        count: 3,
      );
      expect(aug.variations.length, equals(3));
      expect(aug.variations.first.labels, contains('Rotation +1.0°'));
      expect(await endpoints.prediction.listHistory(userA), isEmpty);
    });
  });
}
