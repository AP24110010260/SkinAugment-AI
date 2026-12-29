import 'dart:typed_data';

/// Exact class order preserved from model.py and checkpoint['classes'].
const List<String> kClassNames = [
  'acne',
  'blackheads',
  'dark spots',
  'pores',
  'wrinkles',
];

const Map<String, String> kClassDisplayLabels = {
  'acne': 'Acne',
  'blackheads': 'Blackheads',
  'dark spots': 'Dark Spots',
  'pores': 'Pores',
  'wrinkles': 'Wrinkles',
};

const String kMedicalDisclaimer =
    'SkinAugment AI is an image classification and research tool. '
    'It does not provide medical diagnosis or treatment recommendations.';

const String kGradCamExplanation =
    'Grad-CAM highlights image regions that most influenced the model\'s '
    'predicted class. Warmer colors indicate stronger model attention. '
    'It is a visualization of model focus, not a medical explanation or diagnosis.';

const int kMaxUploadBytes = 10 * 1024 * 1024; // 10 MiB

/// Client-side upload validation checking size and JPG/PNG magic bytes.
/// Serverpod and FastAPI independently re-validate all uploaded files.
String? validateImageUpload(Uint8List bytes, String fileName) {
  if (bytes.isEmpty) {
    return 'The selected file is empty. Please choose a JPG or PNG image.';
  }
  if (bytes.length > kMaxUploadBytes) {
    return 'Image must be smaller than 10 MB.';
  }

  final lower = fileName.toLowerCase();
  final hasAllowedExt =
      lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.png');
  if (!hasAllowedExt) {
    return 'Only JPG, JPEG, and PNG images are supported.';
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

  if (!isJpeg && !isPng) {
    return 'This file does not appear to be a valid JPG or PNG image.';
  }
  return null;
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
}

String formatDisplayLabel(String raw) =>
    kClassDisplayLabels[raw] ?? raw;
