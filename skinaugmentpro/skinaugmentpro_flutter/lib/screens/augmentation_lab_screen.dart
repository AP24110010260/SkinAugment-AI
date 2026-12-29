import 'dart:convert';
import 'dart:typed_data';

// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skinaugmentpro_client/skinaugmentpro_client.dart';

import '../client.dart';
import '../constants.dart';
import '../web_download.dart';

class AugmentationLabScreen extends StatefulWidget {
  const AugmentationLabScreen({super.key});

  @override
  State<AugmentationLabScreen> createState() => _AugmentationLabScreenState();
}

class _AugmentationLabScreenState extends State<AugmentationLabScreen> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedBytes;
  String? _selectedFileName;
  int _count = 4;

  bool _generating = false;
  bool _classifyingOriginal = false;
  int? _classifyingVariationIndex;
  String? _generateError;
  String? _classifyError;
  int? _lastFailedVariationIndex;
  bool _lastFailedWasOriginal = false;

  AugmentationResponse? _augResponse;
  Uint8List? _uprightOriginalBytes;
  final Map<int, Uint8List> _variationBytesByIndex = {};

  PredictionResponse? _originalPrediction;
  final Map<int, PredictionResponse> _variationPredictions = {};

  bool get _isBusy =>
      _generating || _classifyingOriginal || _classifyingVariationIndex != null;

  Future<void> _pickImage() async {
    if (_isBusy) return;
    setState(() {
      _generateError = null;
      _classifyError = null;
    });
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final err = validateImageUpload(bytes, file.name);
      if (err != null) {
        setState(() => _generateError = err);
        return;
      }
      setState(() {
        _selectedBytes = bytes;
        _selectedFileName = file.name;
        _resetResults();
      });
    } catch (_) {
      setState(() {
        _generateError = 'Could not read the selected image file. Please try again.';
      });
    }
  }

  void _clearImage() {
    if (_isBusy) return;
    setState(() {
      _selectedBytes = null;
      _selectedFileName = null;
      _resetResults();
    });
  }

  void _resetResults() {
    _augResponse = null;
    _uprightOriginalBytes = null;
    _variationBytesByIndex.clear();
    _originalPrediction = null;
    _variationPredictions.clear();
    _generateError = null;
    _classifyError = null;
    _lastFailedVariationIndex = null;
    _lastFailedWasOriginal = false;
  }

  Future<void> _generate() async {
    final bytes = _selectedBytes;
    if (bytes == null || _isBusy) return;

    setState(() {
      _generating = true;
      _generateError = null;
      _classifyError = null;
      _augResponse = null;
      _uprightOriginalBytes = null;
      _variationBytesByIndex.clear();
      _originalPrediction = null;
      _variationPredictions.clear();
    });

    try {
      final response = await client.prediction.augment(
        imageBytes: ByteData.sublistView(bytes),
        count: _count,
      );
      final origBytes = base64Decode(response.originalBase64);
      final varMap = <int, Uint8List>{};
      for (final v in response.variations) {
        varMap[v.index] = base64Decode(v.imageBase64);
      }
      if (!mounted) return;
      setState(() {
        _augResponse = response;
        _uprightOriginalBytes = origBytes;
        _variationBytesByIndex
          ..clear()
          ..addAll(varMap);
      });
    } on PredictionApiException catch (e) {
      if (!mounted) return;
      setState(() => _generateError = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _generateError =
            'Could not generate augmented variations. Check backend connection and retry.';
      });
    } finally {
      if (mounted) {
        setState(() => _generating = false);
      }
    }
  }

  Future<void> _classifyOriginal() async {
    final origBytes = _uprightOriginalBytes;
    if (origBytes == null || _isBusy) return;

    setState(() {
      _classifyingOriginal = true;
      _classifyError = null;
      _lastFailedWasOriginal = false;
      _lastFailedVariationIndex = null;
    });

    try {
      final pred = await client.prediction.classifyTransient(
        imageBytes: ByteData.sublistView(origBytes),
      );
      if (!mounted) return;
      setState(() => _originalPrediction = pred);
    } on PredictionApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _classifyError = e.message;
        _lastFailedWasOriginal = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _classifyError = 'Could not classify the original image. Please retry.';
        _lastFailedWasOriginal = true;
      });
    } finally {
      if (mounted) {
        setState(() => _classifyingOriginal = false);
      }
    }
  }

  Future<void> _classifyVariation(int index) async {
    final varBytes = _variationBytesByIndex[index];
    final origBytes = _uprightOriginalBytes;
    if (varBytes == null || origBytes == null || _isBusy) return;

    setState(() {
      _classifyingVariationIndex = index;
      _classifyError = null;
      _lastFailedWasOriginal = false;
      _lastFailedVariationIndex = null;
    });

    try {
      // Ensure original baseline is classified too so comparison is always complete.
      PredictionResponse? origPred = _originalPrediction;
      origPred ??= await client.prediction.classifyTransient(
        imageBytes: ByteData.sublistView(origBytes),
      );
      final varPred = await client.prediction.classifyTransient(
        imageBytes: ByteData.sublistView(varBytes),
      );
      if (!mounted) return;
      setState(() {
        _originalPrediction = origPred;
        _variationPredictions[index] = varPred;
      });
    } on PredictionApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _classifyError = e.message;
        _lastFailedVariationIndex = index;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _classifyError =
            'Could not classify variation $index. Please retry.';
        _lastFailedVariationIndex = index;
      });
    } finally {
      if (mounted) {
        setState(() => _classifyingVariationIndex = null);
      }
    }
  }

  void _downloadSingle(String fileName, Uint8List bytes) {
    final ok = downloadBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: 'image/jpeg',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloads are supported in web browsers.')),
      );
    }
  }

  void _downloadAllZip() {
    final res = _augResponse;
    final orig = _uprightOriginalBytes;
    if (res == null || orig == null) return;
    final zipBytes = buildVariationsZip(
      originalBytes: orig,
      variationBytes:
          res.variations.map((v) => _variationBytesByIndex[v.index]!).toList(),
      variationLabels: res.variations.map((v) => v.labels).toList(),
    );
    final ok = downloadBytes(
      bytes: zipBytes,
      fileName: 'skinaugment_variations.zip',
      mimeType: 'application/zip',
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloads are supported in web browsers.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final crossAxisCount = constraints.maxWidth >= 1100
            ? 2
            : 1;
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 24 : 14,
            vertical: isWide ? 18 : 14,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeaderAndControls(isWide),
                  if (_generateError != null) ...[
                    const SizedBox(height: 14),
                    _ErrorRetryBanner(
                      message: _generateError!,
                      onRetry: _selectedBytes != null && !_isBusy ? _generate : null,
                    ),
                  ],
                  if (_classifyError != null) ...[
                    const SizedBox(height: 14),
                    _ErrorRetryBanner(
                      message: _classifyError!,
                      onRetry: _isBusy
                          ? null
                          : _lastFailedWasOriginal
                              ? _classifyOriginal
                              : _lastFailedVariationIndex != null
                                  ? () => _classifyVariation(
                                        _lastFailedVariationIndex!,
                                      )
                                  : null,
                    ),
                  ],
                  if (_augResponse != null && _uprightOriginalBytes != null) ...[
                    const SizedBox(height: 20),
                    _buildOriginalCard(_augResponse!, _uprightOriginalBytes!),
                    const SizedBox(height: 20),
                    _buildVariationsHeader(_augResponse!),
                    const SizedBox(height: 12),
                    _buildVariationsGrid(_augResponse!, crossAxisCount),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderAndControls(bool isWide) {
    final uploadPanel = Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_fix_high, color: Color(0xFF0F766E)),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Augmentation Lab',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF123B50),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Generates variations via your unmodified augmentation.py through Serverpod & FastAPI. '
              'Phone photos are auto-rotated upright via EXIF and resized (max 640 px) for fast response. '
              'Classifications here are temporary and never saved to History or photo storage.',
              style: TextStyle(fontSize: 12, height: 1.45, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            if (_selectedBytes == null)
              InkWell(
                onTap: _isBusy ? null : _pickImage,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF5EEAD4), width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 32,
                        color: Color(0xFF0F766E),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.icon(
                        onPressed: _isBusy ? null : _pickImage,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Choose JPG or PNG'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF123B50),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          _selectedBytes!,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          '${_selectedFileName ?? "image"} · ${formatBytes(_selectedBytes!.length)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isBusy ? null : _pickImage,
                        icon: const Icon(Icons.swap_horiz, size: 16),
                        label: const Text('Replace'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy ? null : _clearImage,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Remove'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFB91C1C),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );

    final optionsPanel = Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Number of variations',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF123B50),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4F3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$_count',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F766E),
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _count.toDouble(),
              min: 1,
              max: 8,
              divisions: 7,
              label: '$_count',
              activeColor: const Color(0xFF0F766E),
              onChanged: _isBusy ? null : (v) => setState(() => _count = v.round()),
            ),
            const Text(
              'Transforms applied by augmentation.py: rotation (±7°, light-gray fill), brightness, contrast, colour, sharpness, optional blur (25%) & sensor noise (30%).',
              style: TextStyle(fontSize: 11, height: 1.4, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _selectedBytes == null || _isBusy ? null : _generate,
              icon: _generating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                _generating ? 'Generating variations...' : 'Generate Variations',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 6, child: uploadPanel),
          const SizedBox(width: 18),
          Expanded(flex: 4, child: optionsPanel),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [uploadPanel, const SizedBox(height: 14), optionsPanel],
    );
  }

  Widget _buildOriginalCard(AugmentationResponse res, Uint8List origBytes) {
    final pred = _originalPrediction;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Wrap(
          spacing: 18,
          runSpacing: 14,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(
                origBytes,
                width: 180,
                height: 180,
                fit: BoxFit.contain,
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Original (upright ${res.outputWidth}×${res.outputHeight} px, from ${res.originalWidth}×${res.originalHeight})',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF123B50),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: _isBusy ? null : _classifyOriginal,
                        icon: _classifyingOriginal
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.analytics_outlined, size: 18),
                        label: Text(
                          _classifyingOriginal
                              ? 'Classifying...'
                              : pred == null
                                  ? 'Classify Original'
                                  : 'Re-classify Original',
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF123B50),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy
                            ? null
                            : () => _downloadSingle('original.jpg', origBytes),
                        icon: const Icon(Icons.download, size: 16),
                        label: const Text('Download'),
                      ),
                    ],
                  ),
                  if (pred != null) ...[
                    const SizedBox(height: 12),
                    _CompactPredictionSummary(
                      title: 'Original baseline',
                      prediction: pred,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariationsHeader(AugmentationResponse res) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        Text(
          'Generated Variations (${res.variations.length})',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF123B50),
          ),
        ),
        FilledButton.icon(
          onPressed: _isBusy ? null : _downloadAllZip,
          icon: const Icon(Icons.folder_zip_outlined, size: 18),
          label: const Text('Download All (ZIP)'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF123B50),
          ),
        ),
      ],
    );
  }

  Widget _buildVariationsGrid(AugmentationResponse res, int columns) {
    if (columns == 1) {
      return Column(
        children: res.variations
            .map(
              (v) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _buildVariationCard(v),
              ),
            )
            .toList(),
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < res.variations.length; i += 2) {
      final first = res.variations[i];
      final second = i + 1 < res.variations.length ? res.variations[i + 1] : null;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildVariationCard(first)),
              const SizedBox(width: 14),
              Expanded(
                child: second != null
                    ? _buildVariationCard(second)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildVariationCard(AugmentedVariation variation) {
    final bytes = _variationBytesByIndex[variation.index]!;
    final pred = _variationPredictions[variation.index];
    final origPred = _originalPrediction;
    final isClassifyingThis = _classifyingVariationIndex == variation.index;
    final classChanged =
        pred != null && origPred != null && pred.predictedLabel != origPred.predictedLabel;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: classChanged
              ? const Color(0xFFF59E0B)
              : const Color(0xFFE2E8F0),
          width: classChanged ? 1.8 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  'Variation ${variation.index}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF123B50),
                  ),
                ),
                if (pred != null && origPred != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: classChanged
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: classChanged
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF10B981),
                      ),
                    ),
                    child: Text(
                      classChanged
                          ? 'CLASS CHANGED: ${formatDisplayLabel(origPred.predictedLabel)} → ${formatDisplayLabel(pred.predictedLabel)}'
                          : 'Same class',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: classChanged
                            ? const Color(0xFF92400E)
                            : const Color(0xFF065F46),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: Image.memory(bytes, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: variation.labels
                  .map(
                    (lbl) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        lbl,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _isBusy ? null : () => _classifyVariation(variation.index),
                  icon: isClassifyingThis
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.compare_arrows, size: 16),
                  label: Text(isClassifyingThis ? 'Classifying...' : 'Classify this'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _isBusy
                      ? null
                      : () => _downloadSingle(
                            'variation_${variation.index}.jpg',
                            bytes,
                          ),
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Download'),
                ),
              ],
            ),
            if (pred != null && origPred != null) ...[
              const Divider(height: 22),
              _ComparisonTable(original: origPred, variation: pred),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompactPredictionSummary extends StatelessWidget {
  const _CompactPredictionSummary({
    required this.title,
    required this.prediction,
  });

  final String title;
  final PredictionResponse prediction;

  @override
  Widget build(BuildContext context) {
    final entries = <MapEntry<String, double>>[
      MapEntry('acne', prediction.scoreAcne),
      MapEntry('blackheads', prediction.scoreBlackheads),
      MapEntry('dark spots', prediction.scoreDarkSpots),
      MapEntry('pores', prediction.scorePores),
      MapEntry('wrinkles', prediction.scoreWrinkles),
    ];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$title: ${formatDisplayLabel(prediction.predictedLabel)} (${(prediction.confidence * 100).toStringAsFixed(2)}%)',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F766E),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: entries
                .map(
                  (e) => Text(
                    '${formatDisplayLabel(e.key)}: ${(e.value * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({
    required this.original,
    required this.variation,
  });

  final PredictionResponse original;
  final PredictionResponse variation;

  @override
  Widget build(BuildContext context) {
    final origScores = [
      original.scoreAcne,
      original.scoreBlackheads,
      original.scoreDarkSpots,
      original.scorePores,
      original.scoreWrinkles,
    ];
    final varScores = [
      variation.scoreAcne,
      variation.scoreBlackheads,
      variation.scoreDarkSpots,
      variation.scorePores,
      variation.scoreWrinkles,
    ];
    final confDeltaPp = (variation.confidence - original.confidence) * 100;
    final sign = confDeltaPp >= 0 ? '+' : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Original: ${formatDisplayLabel(original.predictedLabel)} (${(original.confidence * 100).toStringAsFixed(2)}%) '
          '→ Variation: ${formatDisplayLabel(variation.predictedLabel)} (${(variation.confidence * 100).toStringAsFixed(2)}%, $sign${confDeltaPp.toStringAsFixed(2)} pp)',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF123B50),
          ),
        ),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(1.5),
            1: FlexColumnWidth(1.0),
            2: FlexColumnWidth(1.0),
            3: FlexColumnWidth(1.0),
          },
          children: [
            const TableRow(
              children: [
                Text('Class', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                Text('Original', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                Text('Variation', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                Text('Change', textAlign: TextAlign.right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
              ],
            ),
            for (var i = 0; i < kClassNames.length; i++)
              TableRow(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      formatDisplayLabel(kClassNames[i]),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF334155)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${(origScores[i] * 100).toStringAsFixed(1)}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${(varScores[i] * 100).toStringAsFixed(1)}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF123B50)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      '${((varScores[i] - origScores[i]) * 100) >= 0 ? "+" : ""}${((varScores[i] - origScores[i]) * 100).toStringAsFixed(1)}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _ErrorRetryBanner extends StatelessWidget {
  const _ErrorRetryBanner({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB91C1C)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
            ),
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
        ],
      ),
    );
  }
}
