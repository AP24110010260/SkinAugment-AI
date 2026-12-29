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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:skinaugmentpro_client/src/protocol/protocol.dart' as _i5hatoe8;
import '../predictions/augmented_variation.dart' as _ipck5xym;

abstract class AugmentationResponse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AugmentationResponse._({
    required this.originalBase64,
    required this.originalMimeType,
    required this.originalWidth,
    required this.originalHeight,
    required this.outputWidth,
    required this.outputHeight,
    required this.variations,
  });

  factory AugmentationResponse({
    required String originalBase64,
    required String originalMimeType,
    required int originalWidth,
    required int originalHeight,
    required int outputWidth,
    required int outputHeight,
    required List<_ipck5xym.AugmentedVariation> variations,
  }) = _AugmentationResponseImpl;

  factory AugmentationResponse.fromJson(
    Map<String, dynamic> jsonSerialization,
  ) {
    return AugmentationResponse(
      originalBase64: jsonSerialization['originalBase64'] as String,
      originalMimeType: jsonSerialization['originalMimeType'] as String,
      originalWidth: jsonSerialization['originalWidth'] as int,
      originalHeight: jsonSerialization['originalHeight'] as int,
      outputWidth: jsonSerialization['outputWidth'] as int,
      outputHeight: jsonSerialization['outputHeight'] as int,
      variations: _i5hatoe8.Protocol()
          .deserialize<List<_ipck5xym.AugmentedVariation>>(
            jsonSerialization['variations'],
          ),
    );
  }

  String originalBase64;

  String originalMimeType;

  int originalWidth;

  int originalHeight;

  int outputWidth;

  int outputHeight;

  List<_ipck5xym.AugmentedVariation> variations;

  /// Returns a shallow copy of this [AugmentationResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AugmentationResponse copyWith({
    String? originalBase64,
    String? originalMimeType,
    int? originalWidth,
    int? originalHeight,
    int? outputWidth,
    int? outputHeight,
    List<_ipck5xym.AugmentedVariation>? variations,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AugmentationResponse',
      'originalBase64': originalBase64,
      'originalMimeType': originalMimeType,
      'originalWidth': originalWidth,
      'originalHeight': originalHeight,
      'outputWidth': outputWidth,
      'outputHeight': outputHeight,
      'variations': variations.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AugmentationResponse',
      'originalBase64': originalBase64,
      'originalMimeType': originalMimeType,
      'originalWidth': originalWidth,
      'originalHeight': originalHeight,
      'outputWidth': outputWidth,
      'outputHeight': outputHeight,
      'variations': variations.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AugmentationResponseImpl extends AugmentationResponse {
  _AugmentationResponseImpl({
    required String originalBase64,
    required String originalMimeType,
    required int originalWidth,
    required int originalHeight,
    required int outputWidth,
    required int outputHeight,
    required List<_ipck5xym.AugmentedVariation> variations,
  }) : super._(
         originalBase64: originalBase64,
         originalMimeType: originalMimeType,
         originalWidth: originalWidth,
         originalHeight: originalHeight,
         outputWidth: outputWidth,
         outputHeight: outputHeight,
         variations: variations,
       );

  /// Returns a shallow copy of this [AugmentationResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AugmentationResponse copyWith({
    String? originalBase64,
    String? originalMimeType,
    int? originalWidth,
    int? originalHeight,
    int? outputWidth,
    int? outputHeight,
    List<_ipck5xym.AugmentedVariation>? variations,
  }) {
    return AugmentationResponse(
      originalBase64: originalBase64 ?? this.originalBase64,
      originalMimeType: originalMimeType ?? this.originalMimeType,
      originalWidth: originalWidth ?? this.originalWidth,
      originalHeight: originalHeight ?? this.originalHeight,
      outputWidth: outputWidth ?? this.outputWidth,
      outputHeight: outputHeight ?? this.outputHeight,
      variations:
          variations ?? this.variations.map((e0) => e0.copyWith()).toList(),
    );
  }
}
