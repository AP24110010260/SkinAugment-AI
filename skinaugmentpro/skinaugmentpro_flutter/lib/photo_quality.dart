import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// Non-blocking photo quality assessment computed client-side before prediction.
///
/// Never blocks upload or prediction, and never modifies the image sent to the
/// EfficientNet-B0 model.
///
/// Note on fairness limitations:
/// Darker skin tones naturally have lower average pixel luminance than lighter
/// skin tones under identical lighting, and lower raw gradient magnitude for
/// identical texture. Therefore, low-light and blur checks are deliberately
/// conservative. Synthetic tests and small photo sets are NOT proof of
/// skin-tone fairness; a diverse real-world evaluation set is required for any
/// fairness claim.
class PhotoQualityReport {
  const PhotoQualityReport({
    required this.width,
    required this.height,
    required this.meanLuma,
    required this.p95Luma,
    required this.darkFraction,
    required this.brightFraction,
    required this.laplacianVariance,
    required this.normalizedLaplacian,
    required this.warnings,
  });

  final int width;
  final int height;
  final double meanLuma;
  final double p95Luma;
  final double darkFraction;
  final double brightFraction;
  final double laplacianVariance;
  final double normalizedLaplacian;
  final List<String> warnings;

  bool get hasWarnings => warnings.isNotEmpty;
}

class BlurMetrics {
  const BlurMetrics({
    required this.laplacianVariance,
    required this.normalizedLaplacian,
  });

  final double laplacianVariance;
  final double normalizedLaplacian;
}

/// Computes 3x3 discrete Laplacian variance and contrast-normalized Laplacian
/// variance on the center region (up to 256x256) of a grayscale luminance grid.
BlurMetrics computeBlurMetrics({
  required int gridWidth,
  required int gridHeight,
  required List<double> luminanceGrid,
}) {
  if (gridWidth < 3 ||
      gridHeight < 3 ||
      luminanceGrid.length < gridWidth * gridHeight) {
    return const BlurMetrics(
      laplacianVariance: 999.0,
      normalizedLaplacian: 999.0,
    );
  }

  final halfW = math.min(128, gridWidth ~/ 2);
  final halfH = math.min(128, gridHeight ~/ 2);
  final cx = gridWidth ~/ 2;
  final cy = gridHeight ~/ 2;
  final x0 = math.max(0, cx - halfW);
  final x1 = math.min(gridWidth, cx + halfW);
  final y0 = math.max(0, cy - halfH);
  final y1 = math.min(gridHeight, cy + halfH);

  if (x1 - x0 < 3 || y1 - y0 < 3) {
    return const BlurMetrics(
      laplacianVariance: 999.0,
      normalizedLaplacian: 999.0,
    );
  }

  // Compute crop luminance std first for contrast normalization.
  var cropSum = 0.0;
  var cropCount = 0;
  for (var y = y0; y < y1; y++) {
    final row = y * gridWidth;
    for (var x = x0; x < x1; x++) {
      cropSum += luminanceGrid[row + x];
      cropCount++;
    }
  }
  final cropMean = cropSum / cropCount;
  var cropVarSum = 0.0;
  for (var y = y0; y < y1; y++) {
    final row = y * gridWidth;
    for (var x = x0; x < x1; x++) {
      final d = luminanceGrid[row + x] - cropMean;
      cropVarSum += d * d;
    }
  }
  final cropVar = cropVarSum / cropCount;

  // Discrete 3x3 Laplacian on interior crop pixels.
  var lapSum = 0.0;
  var lapSqSum = 0.0;
  var lapCount = 0;
  for (var y = y0 + 1; y < y1 - 1; y++) {
    final row = y * gridWidth;
    final rowUp = (y - 1) * gridWidth;
    final rowDown = (y + 1) * gridWidth;
    for (var x = x0 + 1; x < x1 - 1; x++) {
      final val =
          luminanceGrid[rowUp + x] +
          luminanceGrid[rowDown + x] +
          luminanceGrid[row + x - 1] +
          luminanceGrid[row + x + 1] -
          4.0 * luminanceGrid[row + x];
      lapSum += val;
      lapSqSum += val * val;
      lapCount++;
    }
  }
  if (lapCount == 0) {
    return const BlurMetrics(
      laplacianVariance: 999.0,
      normalizedLaplacian: 999.0,
    );
  }

  final lapMean = lapSum / lapCount;
  final lapVar = math.max(0.0, (lapSqSum / lapCount) - lapMean * lapMean);
  final normLap = lapVar / math.max(cropVar, 16.0);

  return BlurMetrics(
    laplacianVariance: lapVar,
    normalizedLaplacian: normLap,
  );
}

/// Pure function evaluated on grayscale luminance samples (0..255) and optional
/// blur metrics so thresholds can be unit-tested without platform codecs.
PhotoQualityReport evaluateLuminanceMetrics({
  required int width,
  required int height,
  required List<double> luminanceSamples,
  BlurMetrics? blurMetrics,
}) {
  if (luminanceSamples.isEmpty) {
    return PhotoQualityReport(
      width: width,
      height: height,
      meanLuma: 0,
      p95Luma: 0,
      darkFraction: 0,
      brightFraction: 0,
      laplacianVariance: 999.0,
      normalizedLaplacian: 999.0,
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
  final lapVar = blurMetrics?.laplacianVariance ?? 999.0;
  final normLap = blurMetrics?.normalizedLaplacian ?? 999.0;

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
  // Conservative blur check (evaluated at 512 px max side, 256 px center crop).
  if (blurMetrics != null && lapVar < 25.0 && normLap < 0.04) {
    warnings.add(
      'This photo appears noticeably blurry or out of focus. You can still predict, though a sharper close-up may help.',
    );
  }

  return PhotoQualityReport(
    width: width,
    height: height,
    meanLuma: meanLuma,
    p95Luma: p95Luma,
    darkFraction: darkFraction,
    brightFraction: brightFraction,
    laplacianVariance: lapVar,
    normalizedLaplacian: normLap,
    warnings: warnings,
  );
}

List<double> _rgbaToLuminance(Uint8List rgba) {
  final samples = List<double>.filled(rgba.length ~/ 4, 0.0);
  var out = 0;
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    samples[out++] = 0.299 * rgba[i] + 0.587 * rgba[i + 1] + 0.114 * rgba[i + 2];
  }
  return samples;
}

/// Decodes a downsampled copy (max side 512 px) using Flutter's built-in codec
/// and computes a non-blocking [PhotoQualityReport] (exposure, glare, size, blur).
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
    final targetW =
        longest > 512 ? math.max(1, (origW * 512 / longest).round()) : origW;
    final targetH =
        longest > 512 ? math.max(1, (origH * 512 / longest).round()) : origH;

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
    final lumaGrid = _rgbaToLuminance(data);
    final blurMetrics = computeBlurMetrics(
      gridWidth: targetW,
      gridHeight: targetH,
      luminanceGrid: lumaGrid,
    );

    return evaluateLuminanceMetrics(
      width: origW,
      height: origH,
      luminanceSamples: lumaGrid,
      blurMetrics: blurMetrics,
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
