import 'dart:typed_data';

// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skinaugmentpro/constants.dart';
import 'package:skinaugmentpro/screens/analyze_screen.dart';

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

  group('AnalyzeScreen UI safeguards', () {
    testWidgets('shows disclaimer and keeps consent unchecked by default',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: AnalyzeScreen())),
      );
      expect(find.textContaining('does not provide medical diagnosis'), findsOneWidget);
      final checkbox = tester.widget<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(checkbox.value, isFalse);
      expect(find.text('Predict'), findsOneWidget);
    });
  });
}
