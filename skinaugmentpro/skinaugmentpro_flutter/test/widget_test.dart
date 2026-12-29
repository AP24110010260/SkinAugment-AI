import 'dart:convert';
import 'dart:typed_data';

// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skinaugmentpro/constants.dart';
import 'package:skinaugmentpro/main.dart';
import 'package:skinaugmentpro/photo_quality.dart';
import 'package:skinaugmentpro/screens/analyze_screen.dart';
import 'package:skinaugmentpro/screens/augmentation_lab_screen.dart';
import 'package:skinaugmentpro/screens/gradcam_viewer.dart';
import 'package:skinaugmentpro/web_download.dart';

final Uint8List _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

double _luma(int r, int g, int b) => 0.299 * r + 0.587 * g + 0.114 * b;

List<double> _gradientSamples(List<int> rgb, double mult) {
  final samples = <double>[];
  for (var i = 0; i < 64; i++) {
    final shade = 0.85 + 0.30 * (i / 63.0);
    final r = (rgb[0] * shade * mult).clamp(0, 255).toDouble();
    final g = (rgb[1] * shade * mult).clamp(0, 255).toDouble();
    final b = (rgb[2] * shade * mult).clamp(0, 255).toDouble();
    samples.add(_luma(r.round(), g.round(), b.round()));
  }
  return samples;
}

void main() {
  group('Upload validation & class order contract', () {
    test('preserves exact five-class order from model.py', () {
      expect(
        kClassNames,
        equals(['acne', 'blackheads', 'dark spots', 'pores', 'wrinkles']),
      );
    });

    test('accepts valid JPEG and PNG magic bytes', () {
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
      final png = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
      ]);
      expect(validateImageUpload(jpeg, 'photo.jpg'), isNull);
      expect(validateImageUpload(jpeg, 'photo.JPEG'), isNull);
      expect(validateImageUpload(png, 'photo.png'), isNull);
    });

    test('rejects empty, wrong extension, spoofed bytes, and oversized files', () {
      expect(validateImageUpload(Uint8List(0), 'a.jpg'), isNotNull);
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);
      expect(validateImageUpload(jpeg, 'a.gif'), isNotNull);
      expect(
        validateImageUpload(Uint8List.fromList([1, 2, 3, 4, 5]), 'fake.jpg'),
        isNotNull,
      );
      final huge = Uint8List(kMaxUploadBytes + 1);
      huge[0] = 0xFF;
      huge[1] = 0xD8;
      huge[2] = 0xFF;
      expect(validateImageUpload(huge, 'big.jpg'), isNotNull);
    });
  });

  group('Skin-tone-fair photo quality warnings (warn-only)', () {
    const tones = <String, List<int>>{
      'Tone I (very fair)': [244, 218, 200],
      'Tone II (fair)': [230, 195, 168],
      'Tone III (light-med)': [209, 167, 130],
      'Tone IV (medium)': [176, 128, 92],
      'Tone V (deep)': [132, 86, 58],
      'Tone VI (very deep)': [82, 52, 36],
    };

    test('does not flag well-lit or softly shaded skin tones I–VI', () {
      for (final mult in [1.0, 0.85, 0.75]) {
        for (final entry in tones.entries) {
          final report = evaluateLuminanceMetrics(
            width: 800,
            height: 800,
            luminanceSamples: _gradientSamples(entry.value, mult),
          );
          expect(
            report.warnings,
            isEmpty,
            reason: '${entry.key} at ${mult}x should not trigger warnings',
          );
        }
      }
    });

    test('flags pitch-dark scenes across all skin tones', () {
      for (final entry in tones.entries) {
        final report = evaluateLuminanceMetrics(
          width: 800,
          height: 800,
          luminanceSamples: _gradientSamples(entry.value, 0.10),
        );
        expect(
          report.warnings.any((w) => w.contains('dark')),
          isTrue,
          reason: '${entry.key} at 0.10x should warn about darkness',
        );
      }
    });

    test('flags small resolution and severe glare', () {
      final small = evaluateLuminanceMetrics(
        width: 160,
        height: 180,
        luminanceSamples: List<double>.filled(64, 150),
      );
      expect(small.warnings.any((w) => w.contains('Small image')), isTrue);

      final glare = evaluateLuminanceMetrics(
        width: 800,
        height: 800,
        luminanceSamples: List<double>.filled(64, 252),
      );
      expect(glare.warnings.any((w) => w.contains('glare')), isTrue);
    });

    test('blur detection flags flat/blurred center crops and preserves sharp edges across tones I–VI', () {
      // Synthetic textured 64x64 patch vs flat blurred patch (note: synthetic tests
      // are NOT proof of real-world skin-tone fairness).
      for (final entry in tones.entries) {
        final base = _luma(entry.value[0], entry.value[1], entry.value[2]);
        final sharpGrid = List<double>.generate(64 * 64, (idx) {
          final x = idx % 64;
          final y = idx ~/ 64;
          final delta = ((x + y) % 2 == 0) ? 0.14 : -0.14;
          return (base * (1.0 + delta)).clamp(0.0, 255.0);
        });
        final blurGrid = List<double>.generate(64 * 64, (idx) {
          final x = idx % 64;
          return (base * (0.94 + 0.12 * (x / 63.0))).clamp(0.0, 255.0);
        });

        final sharpReport = evaluateLuminanceMetrics(
          width: 512,
          height: 512,
          luminanceSamples: sharpGrid,
          blurMetrics: computeBlurMetrics(
            gridWidth: 64,
            gridHeight: 64,
            luminanceGrid: sharpGrid,
          ),
        );
        final blurReport = evaluateLuminanceMetrics(
          width: 512,
          height: 512,
          luminanceSamples: blurGrid,
          blurMetrics: computeBlurMetrics(
            gridWidth: 64,
            gridHeight: 64,
            luminanceGrid: blurGrid,
          ),
        );

        expect(
          sharpReport.warnings.any((w) => w.contains('blurry')),
          isFalse,
          reason: 'Sharp ${entry.key} should not warn blurry',
        );
        expect(
          blurReport.warnings.any((w) => w.contains('blurry')),
          isTrue,
          reason: 'Blurred ${entry.key} should warn blurry',
        );
      }
    });
  });

  group('AnalyzeScreen & GradCamViewer UI checks', () {
    testWidgets('defaults Grad-CAM ON, shows desktop side-by-side, and stacks on mobile',
        (WidgetTester tester) async {
      // Desktop viewport (1280x800)
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AnalyzeScreen())),
      );

      final gradcamSwitch = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );
      expect(gradcamSwitch.value, isTrue);

      final uploadDesktop = tester.getRect(find.byKey(const Key('upload_panel_card')));
      final resultDesktop = tester.getRect(find.byKey(const Key('result_panel_card')));
      expect(resultDesktop.left, greaterThan(uploadDesktop.left));

      // Mobile viewport (390x844)
      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();

      final uploadMobile = tester.getRect(find.byKey(const Key('upload_panel_card')));
      final resultMobile = tester.getRect(find.byKey(const Key('result_panel_card')));
      expect(resultMobile.top, greaterThan(uploadMobile.bottom));
    });

    testWidgets('shows single persistent disclaimer banner via MedicalDisclaimerBar only',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MedicalDisclaimerBar(),
                Expanded(child: AnalyzeScreen()),
              ],
            ),
          ),
        ),
      );
      expect(find.text(kMedicalDisclaimer), findsOneWidget);
      expect(find.textContaining('well-lit close-up'), findsOneWidget);
      final checkbox = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(checkbox.value, isFalse);
      expect(find.text('Predict'), findsOneWidget);
    });

    testWidgets('renders with zero overflow at 390px, 768px, and 1280px widths',
        (WidgetTester tester) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;

      for (final size in const [Size(390, 844), Size(768, 1024), Size(1280, 800)]) {
        tester.view.physicalSize = size;

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  MedicalDisclaimerBar(),
                  Expanded(child: AnalyzeScreen()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(kMedicalDisclaimer), findsOneWidget);

        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  MedicalDisclaimerBar(),
                  Expanded(child: AugmentationLabScreen()),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(kMedicalDisclaimer), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: GradCamViewer(
                  originalBytes: _tinyPng,
                  blendedOverlayBytes: _tinyPng,
                  rawHeatmapBytes: _tinyPng,
                  isWide: size.width >= 960,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
    });

    testWidgets('GradCamViewer switches Blend, Side-by-Side, and Original modes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GradCamViewer(
                originalBytes: _tinyPng,
                blendedOverlayBytes: _tinyPng,
                rawHeatmapBytes: _tinyPng,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Grad-CAM Overlay · features.8'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('45%'), findsOneWidget);

      await tester.tap(find.text('Side-by-Side'));
      await tester.pumpAndSettle();
      expect(find.text('Original Image'), findsOneWidget);
      expect(find.text('Grad-CAM · features.8'), findsOneWidget);

      await tester.tap(find.text('Original'));
      await tester.pumpAndSettle();
      expect(find.text('Original Image'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    });

    testWidgets('AugmentationLabScreen defaults to 4 variations and disables Generate before upload',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AugmentationLabScreen())),
      );
      expect(find.text('Augmentation Lab'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.textContaining('never saved to History'), findsOneWidget);
      final btn = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Generate Variations'),
      );
      expect(btn.onPressed, isNull);
    });

    test('buildVariationsZip creates valid archive with original, variations, and transforms.txt', () {
      final zipBytes = buildVariationsZip(
        originalBytes: _tinyPng,
        variationBytes: [_tinyPng, _tinyPng],
        variationLabels: [
          ['Rotation +1.2°', 'Brightness 1.05x'],
          ['Rotation -2.1°', 'Sensor noise'],
        ],
      );
      final decoded = ZipDecoder().decodeBytes(zipBytes);
      final names = decoded.files.map((f) => f.name).toList();
      expect(names, containsAll(['original.jpg', 'variation_1.jpg', 'variation_2.jpg', 'transforms.txt']));
      final manifestFile = decoded.findFile('transforms.txt')!;
      final manifestText = utf8.decode(manifestFile.content as List<int>);
      expect(manifestText, contains('Rotation +1.2°'));
      expect(manifestText, contains('Sensor noise'));
    });
  });
}
