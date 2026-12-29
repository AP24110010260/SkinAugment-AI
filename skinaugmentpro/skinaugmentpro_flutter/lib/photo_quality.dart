import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Non-blocking photo quality assessment computed client-side before prediction.
///
/// Never blocks upload or prediction, and never modifies the image sent to the
/// EfficientNet-B0 model.
///
/// Skin-tone fairness note:
/// Darker skin tones naturally have lower average pixel luminance than lighter
/// skin tones under identical lighting. Therefore, low-lighting warnings use
/// conservative upper-percentile headroom (p95) and severe near-black shadow
/// clipping (Y < 15) — NOT a naive global mean threshold — calibrated across
/// synthetic Fitzpatrick I–VI–like tones and real Wikimedia skin images.
class PhotoQualityReport {
  const PhotoQualityReport({
    required this.width,
    required this.height,
    required this.meanLuma,
    required this.p95Luma,
    required this.darkFraction,
    required this.brightFraction,
    required this.warnings,
  });

  final int width;
  final int height;
  final double meanLuma;
  final double p95Luma;
  final double darkFraction;
  final double brightFraction;
  final List<String> warnings;

  bool get hasWarnings => warnings.isNotEmpty;
}

/// Pure function evaluated on grayscale luminance samples (0..255) so
/// thresholds can be unit-tested across skin tones without platform codecs.
PhotoQualityReport evaluateLuminanceMetrics({
  required int width,
  required int height,
  required List<double> luminanceSamples,
}) {
  if (luminanceSamples.isEmpty) {
    return PhotoQualityReport(
      width: width,
      height: height,
      meanLuma: 0,
      p95Luma: 0,
      darkFraction: 0,
      brightFraction: 0,
      warnings: const [],
    );
  }

  final sorted = List<double>.from(luminanceSamples)..sort();
  final n = sorted.length;
  var sum = 0.0;
  var darkCount = 0;
  var brightCount = 0;
  for (final y in sorted) {
    sum += y;
    if (y < 15.0) darkCount++;
    if (y > 245.0) brightCount++;
  }
  final meanLuma = sum / n;
  final p95Index = math.min(n - 1, (0.95 * (n - 1)).round());
  final p95Luma = sorted[p95Index];
  final darkFraction = darkCount / n;
  final brightFraction = brightCount / n;

  final warnings = <String>[];
  if (math.min(width, height) < 224) {
    warnings.add(
      'Small image ($width×$height px). A sharper close-up at least 224×224 px generally works better.',
    );
  }
  // Deliberately conservative so well-lit deep skin tones are not falsely flagged.
  if (p95Luma < 42.0 || (darkFraction > 0.65 && p95Luma < 100.0)) {
    warnings.add(
      'This photo looks very dark or heavily shadowed. You can still predict, though brighter, even lighting may give steadier results.',
    );
  }
  if (brightFraction > 0.35) {
    warnings.add(
      'Strong glare or bright overexposure detected, which can wash out skin texture. You can still predict.',
    );
  }

  return PhotoQualityReport(
    width: width,
    height: height,
    meanLuma: meanLuma,
    p95Luma: p95Luma,
    darkFraction: darkFraction,
    brightFraction: brightFraction,
    warnings: warnings,
  );
}

/// Decodes a downsampled copy (max side 128 px) using Flutter's built-in codec
/// and computes a non-blocking [PhotoQualityReport].
Future<PhotoQualityReport?> analyzePhotoQuality(Uint8List bytes) async {
  ui.Codec? probeCodec;
  ui.Codec? scaledCodec;
  ui.Image? probeImage;
  ui.Image? scaledImage;
  try {
    probeCodec = await ui.instantiateImageCodec(bytes);
    final probeFrame = await probeCodec.getNextFrame();
    probeImage = probeFrame.image;
    final origW = probeImage.width;
    final origH = probeImage.height;

    final longest = math.max(origW, origH);
    final targetW = longest > 128 ? math.max(1, (origW * 128 / longest).round()) : origW;
    final targetH = longest > 128 ? math.max(1, (origH * 128 / longest).round()) : origH;

    scaledCodec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: targetW,
      targetHeight: targetH,
    );
    final scaledFrame = await scaledCodec.getNextFrame();
    scaledImage = scaledFrame.image;
    final rgba = await scaledImage.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (rgba == null) return null;

    final data = rgba.buffer.asUint8List(rgba.offsetInBytes, rgba.lengthInBytes);
    final samples = <double>[];
    for (var i = 0; i + 3 < data.length; i += 4) {
      final r = data[i];
      final g = data[i + 1];
      final b = data[i + 2];
      samples.add(0.299 * r + 0.587 * g + 0.114 * b);
    }

    return evaluateLuminanceMetrics(
      width: origW,
      height: origH,
      luminanceSamples: samples,
    );
  } catch (_) {
    // Non-blocking advisory only; never prevent prediction if codec fails.
    return null;
  } finally {
    probeImage?.dispose();
    scaledImage?.dispose();
    probeCodec?.dispose();
    scaledCodec?.dispose();
  }
}
