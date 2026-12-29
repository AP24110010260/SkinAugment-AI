/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:typed_data' as _idt;
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class StoredImagePayload
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  StoredImagePayload._({
    required this.bytes,
    required this.mimeType,
  });

  factory StoredImagePayload({
    required _idt.ByteData bytes,
    required String mimeType,
  }) = _StoredImagePayloadImpl;

  factory StoredImagePayload.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoredImagePayload(
      bytes: _isc.ByteDataJsonExtension.fromJson(jsonSerialization['bytes']),
      mimeType: jsonSerialization['mimeType'] as String,
    );
  }

  _idt.ByteData bytes;

  String mimeType;

  /// Returns a shallow copy of this [StoredImagePayload]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  StoredImagePayload copyWith({
    _idt.ByteData? bytes,
    String? mimeType,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoredImagePayload',
      'bytes': bytes.toJson(),
      'mimeType': mimeType,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StoredImagePayload',
      'bytes': bytes.toJson(),
      'mimeType': mimeType,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _StoredImagePayloadImpl extends StoredImagePayload {
  _StoredImagePayloadImpl({
    required _idt.ByteData bytes,
    required String mimeType,
  }) : super._(
         bytes: bytes,
         mimeType: mimeType,
       );

  /// Returns a shallow copy of this [StoredImagePayload]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  StoredImagePayload copyWith({
    _idt.ByteData? bytes,
    String? mimeType,
  }) {
    return StoredImagePayload(
      bytes: bytes ?? this.bytes.clone(),
      mimeType: mimeType ?? this.mimeType,
    );
  }
}
