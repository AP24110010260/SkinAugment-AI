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

abstract class PredictionRecord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PredictionRecord._({
    this.id,
    required this.userId,
    required this.predictedLabel,
    required this.confidence,
    required this.scoreAcne,
    required this.scoreBlackheads,
    required this.scoreDarkSpots,
    required this.scorePores,
    required this.scoreWrinkles,
    required this.createdAt,
    required this.consentToSavePhoto,
    this.originalImagePath,
    this.heatmapImagePath,
    this.originalMimeType,
    this.targetLayer,
  });

  factory PredictionRecord({
    int? id,
    required String userId,
    required String predictedLabel,
    required double confidence,
    required double scoreAcne,
    required double scoreBlackheads,
    required double scoreDarkSpots,
    required double scorePores,
    required double scoreWrinkles,
    required DateTime createdAt,
    required bool consentToSavePhoto,
    String? originalImagePath,
    String? heatmapImagePath,
    String? originalMimeType,
    String? targetLayer,
  }) = _PredictionRecordImpl;

  factory PredictionRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return PredictionRecord(
      id: jsonSerialization['id'] as int?,
      userId: jsonSerialization['userId'] as String,
      predictedLabel: jsonSerialization['predictedLabel'] as String,
      confidence: (jsonSerialization['confidence'] as num).toDouble(),
      scoreAcne: (jsonSerialization['scoreAcne'] as num).toDouble(),
      scoreBlackheads: (jsonSerialization['scoreBlackheads'] as num).toDouble(),
      scoreDarkSpots: (jsonSerialization['scoreDarkSpots'] as num).toDouble(),
      scorePores: (jsonSerialization['scorePores'] as num).toDouble(),
      scoreWrinkles: (jsonSerialization['scoreWrinkles'] as num).toDouble(),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      consentToSavePhoto: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['consentToSavePhoto'],
      ),
      originalImagePath: jsonSerialization['originalImagePath'] as String?,
      heatmapImagePath: jsonSerialization['heatmapImagePath'] as String?,
      originalMimeType: jsonSerialization['originalMimeType'] as String?,
      targetLayer: jsonSerialization['targetLayer'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String userId;

  String predictedLabel;

  double confidence;

  double scoreAcne;

  double scoreBlackheads;

  double scoreDarkSpots;

  double scorePores;

  double scoreWrinkles;

  DateTime createdAt;

  bool consentToSavePhoto;

  String? originalImagePath;

  String? heatmapImagePath;

  String? originalMimeType;

  String? targetLayer;

  /// Returns a shallow copy of this [PredictionRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PredictionRecord copyWith({
    int? id,
    String? userId,
    String? predictedLabel,
    double? confidence,
    double? scoreAcne,
    double? scoreBlackheads,
    double? scoreDarkSpots,
    double? scorePores,
    double? scoreWrinkles,
    DateTime? createdAt,
    bool? consentToSavePhoto,
    String? originalImagePath,
    String? heatmapImagePath,
    String? originalMimeType,
    String? targetLayer,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PredictionRecord',
      if (id != null) 'id': id,
      'userId': userId,
      'predictedLabel': predictedLabel,
      'confidence': confidence,
      'scoreAcne': scoreAcne,
      'scoreBlackheads': scoreBlackheads,
      'scoreDarkSpots': scoreDarkSpots,
      'scorePores': scorePores,
      'scoreWrinkles': scoreWrinkles,
      'createdAt': createdAt.toJson(),
      'consentToSavePhoto': consentToSavePhoto,
      if (originalImagePath != null) 'originalImagePath': originalImagePath,
      if (heatmapImagePath != null) 'heatmapImagePath': heatmapImagePath,
      if (originalMimeType != null) 'originalMimeType': originalMimeType,
      if (targetLayer != null) 'targetLayer': targetLayer,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PredictionRecord',
      if (id != null) 'id': id,
      'userId': userId,
      'predictedLabel': predictedLabel,
      'confidence': confidence,
      'scoreAcne': scoreAcne,
      'scoreBlackheads': scoreBlackheads,
      'scoreDarkSpots': scoreDarkSpots,
      'scorePores': scorePores,
      'scoreWrinkles': scoreWrinkles,
      'createdAt': createdAt.toJson(),
      'consentToSavePhoto': consentToSavePhoto,
      if (originalImagePath != null) 'originalImagePath': originalImagePath,
      if (heatmapImagePath != null) 'heatmapImagePath': heatmapImagePath,
      if (originalMimeType != null) 'originalMimeType': originalMimeType,
      if (targetLayer != null) 'targetLayer': targetLayer,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PredictionRecordImpl extends PredictionRecord {
  _PredictionRecordImpl({
    int? id,
    required String userId,
    required String predictedLabel,
    required double confidence,
    required double scoreAcne,
    required double scoreBlackheads,
    required double scoreDarkSpots,
    required double scorePores,
    required double scoreWrinkles,
    required DateTime createdAt,
    required bool consentToSavePhoto,
    String? originalImagePath,
    String? heatmapImagePath,
    String? originalMimeType,
    String? targetLayer,
  }) : super._(
         id: id,
         userId: userId,
         predictedLabel: predictedLabel,
         confidence: confidence,
         scoreAcne: scoreAcne,
         scoreBlackheads: scoreBlackheads,
         scoreDarkSpots: scoreDarkSpots,
         scorePores: scorePores,
         scoreWrinkles: scoreWrinkles,
         createdAt: createdAt,
         consentToSavePhoto: consentToSavePhoto,
         originalImagePath: originalImagePath,
         heatmapImagePath: heatmapImagePath,
         originalMimeType: originalMimeType,
         targetLayer: targetLayer,
       );

  /// Returns a shallow copy of this [PredictionRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PredictionRecord copyWith({
    Object? id = _Undefined,
    String? userId,
    String? predictedLabel,
    double? confidence,
    double? scoreAcne,
    double? scoreBlackheads,
    double? scoreDarkSpots,
    double? scorePores,
    double? scoreWrinkles,
    DateTime? createdAt,
    bool? consentToSavePhoto,
    Object? originalImagePath = _Undefined,
    Object? heatmapImagePath = _Undefined,
    Object? originalMimeType = _Undefined,
    Object? targetLayer = _Undefined,
  }) {
    return PredictionRecord(
      id: id is int? ? id : this.id,
      userId: userId ?? this.userId,
      predictedLabel: predictedLabel ?? this.predictedLabel,
      confidence: confidence ?? this.confidence,
      scoreAcne: scoreAcne ?? this.scoreAcne,
      scoreBlackheads: scoreBlackheads ?? this.scoreBlackheads,
      scoreDarkSpots: scoreDarkSpots ?? this.scoreDarkSpots,
      scorePores: scorePores ?? this.scorePores,
      scoreWrinkles: scoreWrinkles ?? this.scoreWrinkles,
      createdAt: createdAt ?? this.createdAt,
      consentToSavePhoto: consentToSavePhoto ?? this.consentToSavePhoto,
      originalImagePath: originalImagePath is String?
          ? originalImagePath
          : this.originalImagePath,
      heatmapImagePath: heatmapImagePath is String?
          ? heatmapImagePath
          : this.heatmapImagePath,
      originalMimeType: originalMimeType is String?
          ? originalMimeType
          : this.originalMimeType,
      targetLayer: targetLayer is String? ? targetLayer : this.targetLayer,
    );
  }
}
