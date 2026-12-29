import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'web_download_stub.dart'
    if (dart.library.js_interop) 'web_download_web.dart' as impl;

/// Triggers a browser file download on Flutter Web (Wasm-compatible).
/// Returns false on non-web platforms.
bool downloadBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) {
  return impl.downloadBytesImpl(
    bytes: bytes,
    fileName: fileName,
    mimeType: mimeType,
  );
}

/// Builds a single ZIP archive containing the upright original image,
/// all augmented variation JPEGs, and a transforms.txt manifest of the exact
/// labels returned by augmentation.py.
Uint8List buildVariationsZip({
  required Uint8List originalBytes,
  required List<Uint8List> variationBytes,
  required List<List<String>> variationLabels,
}) {
  final archive = Archive();
  archive.addFile(
    ArchiveFile('original.jpg', originalBytes.length, originalBytes),
  );

  final manifest = StringBuffer()
    ..writeln('SkinAugment AI Pro — Augmentation Lab Export')
    ..writeln('Generated using unmodified augmentation.py (EXIF-transposed upright).')
    ..writeln('');

  for (var i = 0; i < variationBytes.length; i++) {
    final name = 'variation_${i + 1}.jpg';
    final data = variationBytes[i];
    archive.addFile(ArchiveFile(name, data.length, data));
    manifest.writeln('$name: ${variationLabels[i].join(' · ')}');
  }

  final manifestBytes = Uint8List.fromList(utf8.encode(manifest.toString()));
  archive.addFile(
    ArchiveFile('transforms.txt', manifestBytes.length, manifestBytes),
  );

  final encoded = ZipEncoder().encode(archive);
  return Uint8List.fromList(encoded);
}
