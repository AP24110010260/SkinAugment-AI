import 'dart:convert';
import 'dart:typed_data';

// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skinaugmentpro_client/skinaugmentpro_client.dart';

import '../client.dart';
import '../constants.dart';
import '../photo_quality.dart';
import 'gradcam_viewer.dart';

class AnalyzeScreen extends StatefulWidget {
  const AnalyzeScreen({super.key, this.onHistoryUpdated});

  final VoidCallback? onHistoryUpdated;

  @override
  State<AnalyzeScreen> createState() => _AnalyzeScreenState();
}

class _AnalyzeScreenState extends State<AnalyzeScreen> {
  final ImagePicker _picker = ImagePicker();

  Uint8List? _selectedBytes;
  String? _selectedFileName;
  PhotoQualityReport? _qualityReport;
  bool _includeGradcam = true;
  bool _consentToSavePhoto = false;
  bool _loading = false;
  String? _errorMessage;
  PredictionResponse? _result;

  Future<void> _pickImage() async {
    setState(() {
      _errorMessage = null;
    });
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) return;

      final bytes = await file.readAsBytes();
      final validationError = validateImageUpload(bytes, file.name);
      if (validationError != null) {
        setState(() {
          _errorMessage = validationError;
        });
        return;
      }

      setState(() {
        _selectedBytes = bytes;
        _selectedFileName = file.name;
        _qualityReport = null;
        _result = null;
        _errorMessage = null;
      });
      // Non-blocking quality advisory (never prevents prediction).
      final report = await analyzePhotoQuality(bytes);
      if (mounted && _selectedBytes == bytes) {
        setState(() {
          _qualityReport = report;
        });
      }
    } catch (_) {
      setState(() {
        _errorMessage = 'Could not read the selected image file. Please try again.';
      });
    }
  }

  void _clearImage() {
    setState(() {
      _selectedBytes = null;
      _selectedFileName = null;
      _qualityReport = null;
      _result = null;
      _errorMessage = null;
      _consentToSavePhoto = false;
    });
  }

  Future<void> _runPrediction() async {
    final bytes = _selectedBytes;
    if (bytes == null || _loading) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final response = await client.prediction.predict(
        imageBytes: ByteData.sublistView(bytes),
        includeGradcam: _includeGradcam,
        consentToSavePhoto: _consentToSavePhoto,
      );
      if (!mounted) return;
      setState(() {
        _result = response;
      });
      widget.onHistoryUpdated?.call();
    } on PredictionApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Unable to complete prediction right now. Please check your connection and retry.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 960;
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 24 : 14,
            vertical: isDesktop ? 18 : 14,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _DisclaimerBanner(),
                  const SizedBox(height: 16),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildUploadCard(),
                              const SizedBox(height: 16),
                              _buildControlsCard(),
                            ],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_errorMessage != null) ...[
                                _buildErrorBanner(_errorMessage!),
                                const SizedBox(height: 14),
                              ],
                              if (_result != null)
                                _buildResultCard(
                                  _result!,
                                  constraints.maxWidth >= 1200,
                                )
                              else
                                _buildResultPlaceholder(),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildUploadCard(),
                        const SizedBox(height: 14),
                        _buildControlsCard(),
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 14),
                          _buildErrorBanner(_errorMessage!),
                        ],
                        const SizedBox(height: 16),
                        if (_result != null)
                          _buildResultCard(_result!, false)
                        else
                          _buildResultPlaceholder(),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultPlaceholder() {
    return Card(
      key: const Key('result_panel_card'),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.insights_outlined,
                size: 32,
                color: Color(0xFF0F766E),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _loading
                  ? (_includeGradcam
                      ? 'Running EfficientNet-B0 & Grad-CAM...'
                      : 'Running EfficientNet-B0...')
                  : 'Prediction & Grad-CAM appear here',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF123B50),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Upload a JPG or PNG photo and click Predict to see confidence, '
              'all five class probabilities, and the interactive Grad-CAM heatmap.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.45, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadCard() {
    final hasImage = _selectedBytes != null;
    return Card(
      key: const Key('upload_panel_card'),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF0F766E)),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'Upload Skincare Photograph',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF123B50),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'JPG or PNG · Max 10 MB · Tip: use a well-lit close-up of the skin area.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 14),
            if (!hasImage)
              InkWell(
                onTap: _loading ? null : _pickImage,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 280,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFF5EEAD4),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F4F3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.cloud_upload_outlined,
                          size: 32,
                          color: Color(0xFF0F766E),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Select a JPG or PNG image',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF123B50),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Your image is sent securely through Serverpod only.',
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _loading ? null : _pickImage,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Choose Image'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF123B50),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 300,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.memory(
                        _selectedBytes!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        '${_selectedFileName ?? "image"} · ${formatBytes(_selectedBytes!.length)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF334155),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _loading ? null : _pickImage,
                            icon: const Icon(Icons.swap_horiz, size: 16),
                            label: const Text('Replace'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _loading ? null : _clearImage,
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
                  if (_qualityReport != null && _qualityReport!.hasWarnings) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFCD34D)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.lightbulb_outline, size: 17, color: Color(0xFFB45309)),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Photo Quality Tip (optional — does not block prediction)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ..._qualityReport!.warnings.map(
                            (warning) => Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                '• $warning',
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: Color(0xFF92400E),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsCard() {
    return Card(
      key: const Key('controls_panel_card'),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Prediction Options',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF123B50),
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Generate Grad-CAM heatmap',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Highlights regions that influenced the model prediction (adds processing time).',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              value: _includeGradcam,
              onChanged: _loading
                  ? null
                  : (v) => setState(() => _includeGradcam = v),
            ),
            const Divider(height: 24),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Consent to save this photo privately',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'When checked, your photo (and optional heatmap) is saved in private '
                'storage linked only to your account. Leave unchecked to keep only '
                'prediction metadata and discard the photo.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
              value: _consentToSavePhoto,
              onChanged: _loading
                  ? null
                  : (v) => setState(() => _consentToSavePhoto = v ?? false),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: (_selectedBytes == null || _loading)
                  ? null
                  : _runPrediction,
              icon: _loading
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
                _loading
                    ? (_includeGradcam
                        ? 'Predicting & computing Grad-CAM...'
                        : 'Analyzing image...')
                    : 'Predict',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F766E),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Model: EfficientNet-B0 · 5 classes · Input 224×224 · Reported test accuracy 91.95%',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Color(0xFFB91C1C)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF991B1B), fontSize: 13),
            ),
          ),
          if (_selectedBytes != null && !_loading)
            TextButton.icon(
              onPressed: _runPrediction,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Retry'),
            ),
        ],
      ),
    );
  }

  Widget _buildResultCard(PredictionResponse res, bool isWide) {
    final scores = <MapEntry<String, double>>[
      MapEntry('acne', res.scoreAcne),
      MapEntry('blackheads', res.scoreBlackheads),
      MapEntry('dark spots', res.scoreDarkSpots),
      MapEntry('pores', res.scorePores),
      MapEntry('wrinkles', res.scoreWrinkles),
    ];

    Uint8List? heatmapBytes;
    if (res.heatmapPngBase64 != null && res.heatmapPngBase64!.isNotEmpty) {
      heatmapBytes = base64Decode(res.heatmapPngBase64!);
    }
    Uint8List? rawHeatmapBytes;
    if (res.rawHeatmapPngBase64 != null &&
        res.rawHeatmapPngBase64!.isNotEmpty) {
      rawHeatmapBytes = base64Decode(res.rawHeatmapPngBase64!);
    }

    return Card(
      key: const Key('result_panel_card'),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFF99F6E4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, color: Color(0xFF0F766E)),
                    SizedBox(width: 8),
                    Text(
                      'Classification Result',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF123B50),
                      ),
                    ),
                  ],
                ),
                Chip(
                  avatar: Icon(
                    res.hasStoredPhoto ? Icons.lock_outline : Icons.visibility_off_outlined,
                    size: 16,
                    color: const Color(0xFF0F766E),
                  ),
                  label: Text(
                    res.hasStoredPhoto
                        ? 'Photo saved privately (with consent)'
                        : 'Photo not retained (metadata only)',
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: const Color(0xFFF0FDFA),
                  side: const BorderSide(color: Color(0xFF99F6E4)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 40,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Predicted category',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    Text(
                      formatDisplayLabel(res.predictedLabel),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Model confidence',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    Text(
                      '${(res.confidence * 100).toStringAsFixed(2)}%',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF123B50),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'Class Probabilities',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 12),
            ...scores.map((entry) {
              final isTop = entry.key == res.predictedLabel;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatDisplayLabel(entry.key),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isTop ? FontWeight.w700 : FontWeight.w500,
                            color: isTop
                                ? const Color(0xFF0F766E)
                                : const Color(0xFF475569),
                          ),
                        ),
                        Text(
                          '${(entry.value * 100).toStringAsFixed(2)}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF123B50),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: entry.value.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isTop
                              ? const Color(0xFF0F766E)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (heatmapBytes != null && _selectedBytes != null) ...[
              const Divider(height: 28),
              GradCamViewer(
                originalBytes: _selectedBytes!,
                blendedOverlayBytes: heatmapBytes,
                rawHeatmapBytes: rawHeatmapBytes,
                targetLayer: res.targetLayer ?? 'features.8',
                explanation: res.heatmapExplanation ?? kGradCamExplanation,
                isWide: isWide,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              res.disclaimer,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DisclaimerBanner extends StatelessWidget {
  const _DisclaimerBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline, color: Color(0xFFB45309), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              kMedicalDisclaimer,
              style: TextStyle(fontSize: 13, color: Color(0xFF92400E)),
            ),
          ),
        ],
      ),
    );
  }
}
