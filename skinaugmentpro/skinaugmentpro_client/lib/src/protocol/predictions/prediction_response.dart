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

abstract class PredictionResponse
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PredictionResponse._({
    this.recordId,
    required this.predictedLabel,
    required this.confidence,
    required this.scoreAcne,
    required this.scoreBlackheads,
    required this.scoreDarkSpots,
    required this.scorePores,
    required this.scoreWrinkles,
    required this.classNames,
    required this.savedToHistory,
    required this.consentToSavePhoto,
    required this.hasStoredPhoto,
    required this.hasGradcam,
    this.heatmapPngBase64,
    this.rawHeatmapPngBase64,
    this.heatmapExplanation,
    this.targetLayer,
    required this.disclaimer,
    required this.createdAt,
  });

  factory PredictionResponse({
    int? recordId,
    required String predictedLabel,
    required double confidence,
    required double scoreAcne,
    required double scoreBlackheads,
    required double scoreDarkSpots,
    required double scorePores,
    required double scoreWrinkles,
    required List<String> classNames,
    required bool savedToHistory,
    required bool consentToSavePhoto,
    required bool hasStoredPhoto,
    required bool hasGradcam,
    String? heatmapPngBase64,
    String? rawHeatmapPngBase64,
    String? heatmapExplanation,
    String? targetLayer,
    required String disclaimer,
    required DateTime createdAt,
  }) = _PredictionResponseImpl;

  factory PredictionResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return PredictionResponse(
      recordId: jsonSerialization['recordId'] as int?,
      predictedLabel: jsonSerialization['predictedLabel'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      scoreAcne: (jsonSerialization['scoreAcne'] as num).toDouble(),
      scoreBlackheads: (jsonSerialization['scoreBlackheads'] as num).toDouble(),
      scoreDarkSpots: (jsonSerialization['scoreDarkSpots'] as num).toDouble(),
      scorePores: (jsonSerialization['scorePores'] as num).toDouble(),
      scoreWrinkles: (jsonSerialization['scoreWrinkles'] as num).toDouble(),
      classNames: _i5hatoe8.Protocol().deserialize<List<String>>(
        jsonSerialization['classNames'],
      ),
      savedToHistory: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['savedToHistory'],
      ),
      consentToSavePhoto: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['consentToSavePhoto'],
      ),
      hasStoredPhoto: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasStoredPhoto'],
      ),
      hasGradcam: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['hasGradcam'],
      ),
      heatmapPngBase64: jsonSerialization['heatmapPngBase64'] as String?,
      rawHeatmapPngBase64: jsonSerialization['rawHeatmapPngBase64'] as String?,
      heatmapExplanation: jsonSerialization['heatmapExplanation'] as String?,
      targetLayer: jsonSerialization['targetLayer'] as String?,
      disclaimer: jsonSerialization['disclaimer'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  int? recordId;

  String predictedLabel;

  double confidence;

  double scoreAcne;

  double scoreBlackheads;

  double scoreDarkSpots;

  double scorePores;

  double scoreWrinkles;

  List<String> classNames;

  bool savedToHistory;

  bool consentToSavePhoto;

  bool hasStoredPhoto;

  bool hasGradcam;

  String? heatmapPngBase64;

  String? rawHeatmapPngBase64;

  String? heatmapExplanation;

  String? targetLayer;

  String disclaimer;

  DateTime createdAt;

  /// Returns a shallow copy of this [PredictionResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PredictionResponse copyWith({
    int? recordId,
    String? predictedLabel,
    double? confidence,
    double? scoreAcne,
    double? scoreBlackheads,
    double? scoreDarkSpots,
    double? scorePores,
    double? scoreWrinkles,
    List<String>? classNames,
    bool? savedToHistory,
    bool? consentToSavePhoto,
    bool? hasStoredPhoto,
    bool? hasGradcam,
    String? heatmapPngBase64,
    String? rawHeatmapPngBase64,
    String? heatmapExplanation,
    String? targetLayer,
    String? disclaimer,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PredictionResponse',
      if (recordId != null) 'recordId': recordId,
      'predictedLabel': predictedLabel,
      'confidence': confidence,
      'scoreAcne': scoreAcne,
      'scoreBlackheads': scoreBlackheads,
      'scoreDarkSpots': scoreDarkSpots,
      'scorePores': scorePores,
      'scoreWrinkles': scoreWrinkles,
      'classNames': classNames.toJson(),
      'savedToHistory': savedToHistory,
      'consentToSavePhoto': consentToSavePhoto,
      'hasStoredPhoto': hasStoredPhoto,
      'hasGradcam': hasGradcam,
      if (heatmapPngBase64 != null) 'heatmapPngBase64': heatmapPngBase64,
      if (rawHeatmapPngBase64 != null)
        'rawHeatmapPngBase64': rawHeatmapPngBase64,
      if (heatmapExplanation != null) 'heatmapExplanation': heatmapExplanation,
      if (targetLayer != null) 'targetLayer': targetLayer,
      'disclaimer': disclaimer,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PredictionResponse',
      if (recordId != null) 'recordId': recordId,
      'predictedLabel': predictedLabel,
      'confidence': confidence,
      'scoreAcne': scoreAcne,
      'scoreBlackheads': scoreBlackheads,
      'scoreDarkSpots': scoreDarkSpots,
      'scorePores': scorePores,
      'scoreWrinkles': scoreWrinkles,
      'classNames': classNames.toJson(),
      'savedToHistory': savedToHistory,
      'consentToSavePhoto': consentToSavePhoto,
      'hasStoredPhoto': hasStoredPhoto,
      'hasGradcam': hasGradcam,
      if (heatmapPngBase64 != null) 'heatmapPngBase64': heatmapPngBase64,
      if (rawHeatmapPngBase64 != null)
        'rawHeatmapPngBase64': rawHeatmapPngBase64,
      if (heatmapExplanation != null) 'heatmapExplanation': heatmapExplanation,
      if (targetLayer != null) 'targetLayer': targetLayer,
      'disclaimer': disclaimer,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PredictionResponseImpl extends PredictionResponse {
  _PredictionResponseImpl({
    int? recordId,
    required String predictedLabel,
    required double confidence,
    required double scoreAcne,
    required double scoreBlackheads,
    required double scoreDarkSpots,
    required double scorePores,
    required double scoreWrinkles,
    required List<String> classNames,
    required bool savedToHistory,
    required bool consentToSavePhoto,
    required bool hasStoredPhoto,
    required bool hasGradcam,
    String? heatmapPngBase64,
    String? rawHeatmapPngBase64,
    String? heatmapExplanation,
    String? targetLayer,
    required String disclaimer,
    required DateTime createdAt,
  }) : super._(
         recordId: recordId,
         predictedLabel: predictedLabel,
         confidence: confidence,
         scoreAcne: scoreAcne,
         scoreBlackheads: scoreBlackheads,
         scoreDarkSpots: scoreDarkSpots,
         scorePores: scorePores,
         scoreWrinkles: scoreWrinkles,
         classNames: classNames,
         savedToHistory: savedToHistory,
         consentToSavePhoto: consentToSavePhoto,
         hasStoredPhoto: hasStoredPhoto,
         hasGradcam: hasGradcam,
         heatmapPngBase64: heatmapPngBase64,
         rawHeatmapPngBase64: rawHeatmapPngBase64,
         heatmapExplanation: heatmapExplanation,
         targetLayer: targetLayer,
         disclaimer: disclaimer,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [PredictionResponse]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PredictionResponse copyWith({
    Object? recordId = _Undefined,
    String? predictedLabel,
    double? confidence,
    double? scoreAcne,
    double? scoreBlackheads,
    double? scoreDarkSpots,
    double? scorePores,
    double? scoreWrinkles,
    List<String>? classNames,
    bool? savedToHistory,
    bool? consentToSavePhoto,
    bool? hasStoredPhoto,
    bool? hasGradcam,
    Object? heatmapPngBase64 = _Undefined,
    Object? rawHeatmapPngBase64 = _Undefined,
    Object? heatmapExplanation = _Undefined,
    Object? targetLayer = _Undefined,
    String? disclaimer,
    DateTime? createdAt,
  }) {
    return PredictionResponse(
      recordId: recordId is int? ? recordId : this.recordId,
      predictedLabel: predictedLabel ?? this.predictedLabel,
      confidence: confidence ?? this.confidence,
      scoreAcne: scoreAcne ?? this.scoreAcne,
      scoreBlackheads: scoreBlackheads ?? this.scoreBlackheads,
      scoreDarkSpots: scoreDarkSpots ?? this.scoreDarkSpots,
      scorePores: scorePores ?? this.scorePores,
      scoreWrinkles: scoreWrinkles ?? this.scoreWrinkles,
      classNames: classNames ?? this.classNames.map((e0) => e0).toList(),
      savedToHistory: savedToHistory ?? this.savedToHistory,
      consentToSavePhoto: consentToSavePhoto ?? this.consentToSavePhoto,
      hasStoredPhoto: hasStoredPhoto ?? this.hasStoredPhoto,
      hasGradcam: hasGradcam ?? this.hasGradcam,
      heatmapPngBase64: heatmapPngBase64 is String?
          ? heatmapPngBase64
          : this.heatmapPngBase64,
      rawHeatmapPngBase64: rawHeatmapPngBase64 is String?
          ? rawHeatmapPngBase64
          : this.rawHeatmapPngBase64,
      heatmapExplanation: heatmapExplanation is String?
          ? heatmapExplanation
          : this.heatmapExplanation,
      targetLayer: targetLayer is String? ? targetLayer : this.targetLayer,
      disclaimer: disclaimer ?? this.disclaimer,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
