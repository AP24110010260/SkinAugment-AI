import 'dart:typed_data';

// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../constants.dart';

enum _GradCamViewMode { blend, sideBySide, original }

/// Interactive Grad-CAM visualization with Side-by-Side, Interactive Blend
/// (0%–100% opacity slider), and Original modes.
///
/// When [rawHeatmapBytes] is provided (pure colormap PNG), blending goes smoothly
/// from 0% original to 100% pure heatmap. When viewing an older saved record
/// with only [blendedOverlayBytes], it still supports interactive blending.
class GradCamViewer extends StatefulWidget {
  const GradCamViewer({
    super.key,
    required this.originalBytes,
    required this.blendedOverlayBytes,
    this.rawHeatmapBytes,
    this.targetLayer = 'features.8',
    this.explanation = kGradCamExplanation,
    this.isWide = true,
  });

  final Uint8List originalBytes;
  final Uint8List blendedOverlayBytes;
  final Uint8List? rawHeatmapBytes;
  final String targetLayer;
  final String explanation;
  final bool isWide;

  @override
  State<GradCamViewer> createState() => _GradCamViewerState();
}

class _GradCamViewerState extends State<GradCamViewer> {
  _GradCamViewMode _mode = _GradCamViewMode.blend;
  double _opacity = 0.45;

  @override
  Widget build(BuildContext context) {
    final overlayLayer = widget.rawHeatmapBytes ?? widget.blendedOverlayBytes;
    final cleanLayer = widget.targetLayer.replaceAll(RegExp(r'\s*\(.*\)'), '').trim();
    final layerLabel = cleanLayer.isEmpty ? 'features.8' : cleanLayer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 10,
          children: [
            Text(
              'Grad-CAM Overlay · $layerLabel',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF123B50),
              ),
            ),
            SegmentedButton<_GradCamViewMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: _GradCamViewMode.blend,
                  label: Text('Blend'),
                ),
                ButtonSegment(
                  value: _GradCamViewMode.sideBySide,
                  label: Text('Side-by-Side'),
                ),
                ButtonSegment(
                  value: _GradCamViewMode.original,
                  label: Text('Original'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                setState(() => _mode = selection.first);
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_mode == _GradCamViewMode.blend) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 340),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.memory(
                          widget.originalBytes,
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                        ),
                        Opacity(
                          opacity: _opacity,
                          child: Image.memory(
                            overlayLayer,
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Heatmap opacity',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: _opacity,
                        min: 0.0,
                        max: 1.0,
                        divisions: 20,
                        activeColor: const Color(0xFF0F766E),
                        label: '${(_opacity * 100).round()}%',
                        onChanged: (value) => setState(() => _opacity = value),
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '${(_opacity * 100).round()}%',
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF123B50),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (_mode == _GradCamViewMode.sideBySide) ...[
          if (widget.isWide)
            Row(
              children: [
                Expanded(
                  child: _ViewerTile(
                    title: 'Original Image',
                    bytes: widget.originalBytes,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _ViewerTile(
                    title: 'Grad-CAM · $layerLabel',
                    bytes: widget.blendedOverlayBytes,
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                _ViewerTile(
                  title: 'Original Image',
                  bytes: widget.originalBytes,
                ),
                const SizedBox(height: 12),
                _ViewerTile(
                  title: 'Grad-CAM · $layerLabel',
                  bytes: widget.blendedOverlayBytes,
                ),
              ],
            ),
        ] else ...[
          _ViewerTile(
            title: 'Original Image',
            bytes: widget.originalBytes,
          ),
        ],
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Text(
            widget.explanation,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Color(0xFF475569),
            ),
          ),
        ),
      ],
    );
  }
}

class _ViewerTile extends StatelessWidget {
  const _ViewerTile({required this.title, required this.bytes});

  final String title;
  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          ),
        ],
      ),
    );
  }
}
