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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class PredictionRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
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
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      consentToSavePhoto: _is.BoolJsonExtension.fromJson(
        jsonSerialization['consentToSavePhoto'],
      ),
      originalImagePath: jsonSerialization['originalImagePath'] as String?,
      heatmapImagePath: jsonSerialization['heatmapImagePath'] as String?,
      originalMimeType: jsonSerialization['originalMimeType'] as String?,
      targetLayer: jsonSerialization['targetLayer'] as String?,
    );
  }

  static final t = PredictionRecordTable();

  static const db = PredictionRecordRepository._();

  @override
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

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PredictionRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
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

  static PredictionRecordInclude include() {
    return PredictionRecordInclude._();
  }

  static PredictionRecordIncludeList includeList({
    _is.WhereExpressionBuilder<PredictionRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    PredictionRecordInclude? include,
  }) {
    return PredictionRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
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
  @_is.useResult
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

class PredictionRecordUpdateTable
    extends _is.UpdateTable<PredictionRecordTable> {
  PredictionRecordUpdateTable(super.table);

  _is.ColumnValue<String, String> userId(String value) => _is.ColumnValue(
    table.userId,
    value,
  );

  _is.ColumnValue<String, String> predictedLabel(String value) =>
      _is.ColumnValue(
        table.predictedLabel,
        value,
      );

  _is.ColumnValue<double, double> confidence(double value) => _is.ColumnValue(
    table.confidence,
    value,
  );

  _is.ColumnValue<double, double> scoreAcne(double value) => _is.ColumnValue(
    table.scoreAcne,
    value,
  );

  _is.ColumnValue<double, double> scoreBlackheads(double value) =>
      _is.ColumnValue(
        table.scoreBlackheads,
        value,
      );

  _is.ColumnValue<double, double> scoreDarkSpots(double value) =>
      _is.ColumnValue(
        table.scoreDarkSpots,
        value,
      );

  _is.ColumnValue<double, double> scorePores(double value) => _is.ColumnValue(
    table.scorePores,
    value,
  );

  _is.ColumnValue<double, double> scoreWrinkles(double value) =>
      _is.ColumnValue(
        table.scoreWrinkles,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );

  _is.ColumnValue<bool, bool> consentToSavePhoto(bool value) => _is.ColumnValue(
    table.consentToSavePhoto,
    value,
  );

  _is.ColumnValue<String, String> originalImagePath(String? value) =>
      _is.ColumnValue(
        table.originalImagePath,
        value,
      );

  _is.ColumnValue<String, String> heatmapImagePath(String? value) =>
      _is.ColumnValue(
        table.heatmapImagePath,
        value,
      );

  _is.ColumnValue<String, String> originalMimeType(String? value) =>
      _is.ColumnValue(
        table.originalMimeType,
        value,
      );

  _is.ColumnValue<String, String> targetLayer(String? value) => _is.ColumnValue(
    table.targetLayer,
    value,
  );
}

class PredictionRecordTable extends _is.Table<int?> {
  PredictionRecordTable({super.tableRelation})
    : super(tableName: 'prediction_record') {
    updateTable = PredictionRecordUpdateTable(this);
    userId = _is.ColumnString(
      'userId',
      this,
    );
    predictedLabel = _is.ColumnString(
      'predictedLabel',
      this,
    );
    confidence = _is.ColumnDouble(
      'confidence',
      this,
    );
    scoreAcne = _is.ColumnDouble(
      'scoreAcne',
      this,
    );
    scoreBlackheads = _is.ColumnDouble(
      'scoreBlackheads',
      this,
    );
    scoreDarkSpots = _is.ColumnDouble(
      'scoreDarkSpots',
      this,
    );
    scorePores = _is.ColumnDouble(
      'scorePores',
      this,
    );
    scoreWrinkles = _is.ColumnDouble(
      'scoreWrinkles',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
    consentToSavePhoto = _is.ColumnBool(
      'consentToSavePhoto',
      this,
    );
    originalImagePath = _is.ColumnString(
      'originalImagePath',
      this,
    );
    heatmapImagePath = _is.ColumnString(
      'heatmapImagePath',
      this,
    );
    originalMimeType = _is.ColumnString(
      'originalMimeType',
      this,
    );
    targetLayer = _is.ColumnString(
      'targetLayer',
      this,
    );
  }

  late final PredictionRecordUpdateTable updateTable;

  late final _is.ColumnString userId;

  late final _is.ColumnString predictedLabel;

  late final _is.ColumnDouble confidence;

  late final _is.ColumnDouble scoreAcne;

  late final _is.ColumnDouble scoreBlackheads;

  late final _is.ColumnDouble scoreDarkSpots;

  late final _is.ColumnDouble scorePores;

  late final _is.ColumnDouble scoreWrinkles;

  late final _is.ColumnDateTime createdAt;

  late final _is.ColumnBool consentToSavePhoto;

  late final _is.ColumnString originalImagePath;

  late final _is.ColumnString heatmapImagePath;

  late final _is.ColumnString originalMimeType;

  late final _is.ColumnString targetLayer;

  @override
  List<_is.Column> get columns => [
    id,
    userId,
    predictedLabel,
    confidence,
    scoreAcne,
    scoreBlackheads,
    scoreDarkSpots,
    scorePores,
    scoreWrinkles,
    createdAt,
    consentToSavePhoto,
    originalImagePath,
    heatmapImagePath,
    originalMimeType,
    targetLayer,
  ];
}

class PredictionRecordInclude extends _is.IncludeObject {
  PredictionRecordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PredictionRecord.t;
}

class PredictionRecordIncludeList extends _is.IncludeList {
  PredictionRecordIncludeList._({
    _is.WhereExpressionBuilder<PredictionRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PredictionRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PredictionRecord.t;
}

class PredictionRecordRepository {
  const PredictionRecordRepository._();

  /// Returns a list of [PredictionRecord]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<PredictionRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PredictionRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PredictionRecord>(
      where: where?.call(PredictionRecord.t),
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PredictionRecord]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `PredictionRecord.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<PredictionRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PredictionRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PredictionRecord>(
      where: where?.call(PredictionRecord.t),
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PredictionRecord] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<PredictionRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PredictionRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PredictionRecord>(
      where: where?.call(PredictionRecord.t),
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PredictionRecord] by its [id] or null if no such row exists.
  Future<PredictionRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PredictionRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PredictionRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [PredictionRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PredictionRecord>> insert(
    _is.DatabaseSession session,
    List<PredictionRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PredictionRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PredictionRecord] and returns the inserted row.
  ///
  /// The returned [PredictionRecord] will have its `id` field set.
  Future<PredictionRecord> insertRow(
    _is.DatabaseSession session,
    PredictionRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PredictionRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PredictionRecord]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [PredictionRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PredictionRecord>> upsert(
    _is.DatabaseSession session,
    List<PredictionRecord> rows, {
    required _is.ColumnSelections<PredictionRecordTable> conflictColumns,
    _is.ColumnSelections<PredictionRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<PredictionRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PredictionRecord>(
      rows,
      conflictColumns: conflictColumns(PredictionRecord.t),
      updateColumns: updateColumns?.call(PredictionRecord.t),
      updateWhere: updateWhere?.call(PredictionRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PredictionRecord] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [PredictionRecord] will have its `id` field set.
  Future<PredictionRecord?> upsertRow(
    _is.DatabaseSession session,
    PredictionRecord row, {
    required _is.ColumnSelections<PredictionRecordTable> conflictColumns,
    _is.ColumnSelections<PredictionRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<PredictionRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PredictionRecord>(
      row,
      conflictColumns: conflictColumns(PredictionRecord.t),
      updateColumns: updateColumns?.call(PredictionRecord.t),
      updateWhere: updateWhere?.call(PredictionRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [PredictionRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PredictionRecord>> update(
    _is.DatabaseSession session,
    List<PredictionRecord> rows, {
    _is.ColumnSelections<PredictionRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PredictionRecord>(
      rows,
      columns: columns?.call(PredictionRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PredictionRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PredictionRecord> updateRow(
    _is.DatabaseSession session,
    PredictionRecord row, {
    _is.ColumnSelections<PredictionRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PredictionRecord>(
      row,
      columns: columns?.call(PredictionRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PredictionRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PredictionRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PredictionRecordUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PredictionRecord>(
      id,
      columnValues: columnValues(PredictionRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PredictionRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PredictionRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PredictionRecordUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PredictionRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PredictionRecord>(
      columnValues: columnValues(PredictionRecord.t.updateTable),
      where: where(PredictionRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PredictionRecord]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PredictionRecord>> delete(
    _is.DatabaseSession session,
    List<PredictionRecord> rows, {
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PredictionRecord>(
      rows,
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PredictionRecord].
  Future<PredictionRecord> deleteRow(
    _is.DatabaseSession session,
    PredictionRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PredictionRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PredictionRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PredictionRecordTable> where,
    _is.OrderByBuilder<PredictionRecordTable>? orderBy,
    _is.OrderByListBuilder<PredictionRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PredictionRecord>(
      where: where(PredictionRecord.t),
      orderBy: orderBy?.call(PredictionRecord.t),
      orderByList: orderByList?.call(PredictionRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PredictionRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PredictionRecord>(
      where: where?.call(PredictionRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PredictionRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PredictionRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PredictionRecord>(
      where: where(PredictionRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
