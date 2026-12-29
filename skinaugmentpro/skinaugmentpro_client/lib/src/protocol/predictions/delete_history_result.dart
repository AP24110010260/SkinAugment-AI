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

abstract class DeleteHistoryResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DeleteHistoryResult._({
    required this.deletedRecords,
    required this.failedFileDeletions,
  });

  factory DeleteHistoryResult({
    required int deletedRecords,
    required int failedFileDeletions,
  }) = _DeleteHistoryResultImpl;

  factory DeleteHistoryResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return DeleteHistoryResult(
      deletedRecords: jsonSerialization['deletedRecords'] as int,
      failedFileDeletions: jsonSerialization['failedFileDeletions'] as int,
    );
  }

  int deletedRecords;

  int failedFileDeletions;

  /// Returns a shallow copy of this [DeleteHistoryResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DeleteHistoryResult copyWith({
    int? deletedRecords,
    int? failedFileDeletions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DeleteHistoryResult',
      'deletedRecords': deletedRecords,
      'failedFileDeletions': failedFileDeletions,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DeleteHistoryResult',
      'deletedRecords': deletedRecords,
      'failedFileDeletions': failedFileDeletions,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DeleteHistoryResultImpl extends DeleteHistoryResult {
  _DeleteHistoryResultImpl({
    required int deletedRecords,
    required int failedFileDeletions,
  }) : super._(
         deletedRecords: deletedRecords,
         failedFileDeletions: failedFileDeletions,
       );

  /// Returns a shallow copy of this [DeleteHistoryResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DeleteHistoryResult copyWith({
    int? deletedRecords,
    int? failedFileDeletions,
  }) {
    return DeleteHistoryResult(
      deletedRecords: deletedRecords ?? this.deletedRecords,
      failedFileDeletions: failedFileDeletions ?? this.failedFileDeletions,
    );
  }
}
