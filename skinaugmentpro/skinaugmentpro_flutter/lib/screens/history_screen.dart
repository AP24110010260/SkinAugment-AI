import 'dart:typed_data';

// Serverpod's Flutter packages build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:skinaugmentpro_client/skinaugmentpro_client.dart';

import '../client.dart';
import '../constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.refreshToken});

  final int refreshToken;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PredictionRecord> _records = [];
  bool _loading = true;
  bool _busyAction = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _loadHistory();
    }
  }

  Future<void> _loadHistory() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await client.prediction.listHistory();
      if (!mounted) return;
      setState(() {
        _records = rows;
      });
    } on PredictionApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Failed to load prediction history.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _deleteSingle(PredictionRecord record) async {
    final id = record.id;
    if (id == null) return;
    final confirmed = await _confirmDialog(
      title: 'Delete prediction?',
      body:
          'This removes the prediction metadata and any privately stored photo '
          'or Grad-CAM overlay permanently.',
      confirmLabel: 'Delete',
    );
    if (!confirmed) return;

    setState(() => _busyAction = true);
    try {
      await client.prediction.deleteRecord(recordId: id);
      await _loadHistory();
    } on PredictionApiException catch (e) {
      _showSnack(e.message, isError: true);
    } catch (_) {
      _showSnack('Could not delete record.', isError: true);
    } finally {
      if (mounted) setState(() => _busyAction = false);
    }
  }

  Future<void> _deleteAll() async {
    final confirmed = await _confirmDialog(
      title: 'Delete all history?',
      body:
          'This permanently deletes all ${_records.length} prediction record(s) '
          'and every privately stored photo associated with your account.',
      confirmLabel: 'Delete All',
    );
    if (!confirmed) return;

    setState(() => _busyAction = true);
    try {
      final res = await client.prediction.deleteAllHistory();
      if (res.failedFileDeletions > 0) {
        _showSnack(
          'Deleted ${res.deletedRecords} record(s); ${res.failedFileDeletions} file deletion(s) failed.',
          isError: true,
        );
      } else {
        _showSnack('Deleted ${res.deletedRecords} record(s).');
      }
      await _loadHistory();
    } on PredictionApiException catch (e) {
      _showSnack(e.message, isError: true);
    } catch (_) {
      _showSnack('Could not delete all history.', isError: true);
    } finally {
      if (mounted) setState(() => _busyAction = false);
    }
  }

  Future<void> _openPrivateImages(PredictionRecord record) async {
    final id = record.id;
    if (id == null) return;
    showDialog<void>(
      context: context,
      builder: (_) => _PrivateImageDialog(
        recordId: id,
        hasHeatmap: record.heatmapImagePath != null,
        predictedLabel: record.predictedLabel,
      ),
    );
  }

  Future<bool> _confirmDialog({
    required String title,
    required String body,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result == true;
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFB91C1C) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prediction History',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF123B50),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Only visible to your account. Photos appear only when saved with consent.',
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _loading || _busyAction ? null : _loadHistory,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Refresh'),
                      ),
                      if (_records.isNotEmpty)
                        FilledButton.icon(
                          onPressed: _loading || _busyAction ? null : _deleteAll,
                          icon: const Icon(Icons.delete_sweep, size: 18),
                          label: const Text('Delete All History'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFB91C1C),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.all(48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Card(
                  color: const Color(0xFFFEF2F2),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFFECACA)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(_error!, style: const TextStyle(color: Color(0xFF991B1B))),
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: _loadHistory, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              else if (_records.isEmpty)
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(Icons.history, size: 40, color: Color(0xFF94A3B8)),
                        SizedBox(height: 12),
                        Text(
                          'No predictions yet',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF334155),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Run an image classification from the Analyze tab to see your history here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ..._records.map((record) {
                  final localTime = record.createdAt.toLocal();
                  final ts =
                      '${localTime.year}-${localTime.month.toString().padLeft(2, '0')}-${localTime.day.toString().padLeft(2, '0')} '
                      '${localTime.hour.toString().padLeft(2, '0')}:${localTime.minute.toString().padLeft(2, '0')}';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${formatDisplayLabel(record.predictedLabel)} · ${(record.confidence * 100).toStringAsFixed(2)}%',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF123B50),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ts,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Chip(
                                    label: Text(
                                      record.originalImagePath != null
                                          ? 'Private photo saved'
                                          : 'Metadata only',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                    backgroundColor: record.originalImagePath != null
                                        ? const Color(0xFFF0FDFA)
                                        : const Color(0xFFF1F5F9),
                                  ),
                                  if (record.originalImagePath != null)
                                    OutlinedButton.icon(
                                      onPressed: _busyAction
                                          ? null
                                          : () => _openPrivateImages(record),
                                      icon: const Icon(Icons.lock_open, size: 16),
                                      label: Text(
                                        record.heatmapImagePath != null
                                            ? 'View Photo & Grad-CAM'
                                            : 'View Photo',
                                      ),
                                    ),
                                  IconButton(
                                    onPressed: _busyAction
                                        ? null
                                        : () => _deleteSingle(record),
                                    tooltip: 'Delete record',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFFB91C1C),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 14,
                            runSpacing: 6,
                            children: [
                              _ScorePill('Acne', record.scoreAcne),
                              _ScorePill('Blackheads', record.scoreBlackheads),
                              _ScorePill('Dark Spots', record.scoreDarkSpots),
                              _ScorePill('Pores', record.scorePores),
                              _ScorePill('Wrinkles', record.scoreWrinkles),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill(this.label, this.value);

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: ${(value * 100).toStringAsFixed(1)}%',
      style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
    );
  }
}

class _PrivateImageDialog extends StatefulWidget {
  const _PrivateImageDialog({
    required this.recordId,
    required this.hasHeatmap,
    required this.predictedLabel,
  });

  final int recordId;
  final bool hasHeatmap;
  final String predictedLabel;

  @override
  State<_PrivateImageDialog> createState() => _PrivateImageDialogState();
}

class _PrivateImageDialogState extends State<_PrivateImageDialog> {
  Uint8List? _original;
  Uint8List? _heatmap;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final orig = await client.prediction.getRecordImage(
        recordId: widget.recordId,
        kind: 'original',
      );
      final origBytes = orig.bytes.buffer.asUint8List(
        orig.bytes.offsetInBytes,
        orig.bytes.lengthInBytes,
      );
      Uint8List? heatBytes;
      if (widget.hasHeatmap) {
        final heat = await client.prediction.getRecordImage(
          recordId: widget.recordId,
          kind: 'heatmap',
        );
        heatBytes = heat.bytes.buffer.asUint8List(
          heat.bytes.offsetInBytes,
          heat.bytes.lengthInBytes,
        );
      }
      if (!mounted) return;
      setState(() {
        _original = origBytes;
        _heatmap = heatBytes;
        _loading = false;
      });
    } on PredictionApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to retrieve stored image.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Private Record #${widget.recordId} (${formatDisplayLabel(widget.predictedLabel)})',
      ),
      content: SizedBox(
        width: 720,
        child: _loading
            ? const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null
                ? Text(_error!, style: const TextStyle(color: Color(0xFFB91C1C)))
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: [
                            if (_original != null)
                              SizedBox(
                                width: _heatmap != null ? 330 : 480,
                                child: Column(
                                  children: [
                                    const Text(
                                      'Original (private storage)',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 6),
                                    Image.memory(_original!, fit: BoxFit.contain),
                                  ],
                                ),
                              ),
                            if (_heatmap != null)
                              SizedBox(
                                width: 330,
                                child: Column(
                                  children: [
                                    const Text(
                                      'Grad-CAM Overlay',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 6),
                                    Image.memory(_heatmap!, fit: BoxFit.contain),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        if (_heatmap != null) ...[
                          const SizedBox(height: 12),
                          const Text(
                            kGradCamExplanation,
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ],
                    ),
                  ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
