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
import 'package:serverpod/serverpod.dart' as _is;
import 'package:skinaugmentpro_server/src/generated/protocol.dart' as _imwlqn5r;

abstract class AugmentedVariation
    implements _is.SerializableModel, _is.ProtocolSerialization {
  AugmentedVariation._({
    required this.index,
    required this.imageBase64,
    required this.mimeType,
    required this.labels,
  });

  factory AugmentedVariation({
    required int index,
    required String imageBase64,
    required String mimeType,
    required List<String> labels,
  }) = _AugmentedVariationImpl;

  factory AugmentedVariation.fromJson(Map<String, dynamic> jsonSerialization) {
    return AugmentedVariation(
      index: jsonSerialization['index'] as int,
      imageBase64: jsonSerialization['imageBase64'] as String,
      mimeType: jsonSerialization['mimeType'] as String,
      labels: _imwlqn5r.Protocol().deserialize<List<String>>(
        jsonSerialization['labels'],
      ),
    );
  }

  int index;

  String imageBase64;

  String mimeType;

  List<String> labels;

  /// Returns a shallow copy of this [AugmentedVariation]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  AugmentedVariation copyWith({
    int? index,
    String? imageBase64,
    String? mimeType,
    List<String>? labels,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AugmentedVariation',
      'index': index,
      'imageBase64': imageBase64,
      'mimeType': mimeType,
      'labels': labels.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AugmentedVariation',
      'index': index,
      'imageBase64': imageBase64,
      'mimeType': mimeType,
      'labels': labels.toJson(),
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _AugmentedVariationImpl extends AugmentedVariation {
  _AugmentedVariationImpl({
    required int index,
    required String imageBase64,
    required String mimeType,
    required List<String> labels,
  }) : super._(
         index: index,
         imageBase64: imageBase64,
         mimeType: mimeType,
         labels: labels,
       );

  /// Returns a shallow copy of this [AugmentedVariation]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  AugmentedVariation copyWith({
    int? index,
    String? imageBase64,
    String? mimeType,
    List<String>? labels,
  }) {
    return AugmentedVariation(
      index: index ?? this.index,
      imageBase64: imageBase64 ?? this.imageBase64,
      mimeType: mimeType ?? this.mimeType,
      labels: labels ?? this.labels.map((e0) => e0).toList(),
    );
  }
}
