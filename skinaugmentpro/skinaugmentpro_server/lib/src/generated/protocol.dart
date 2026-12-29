/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import 'package:skinaugmentpro_server/src/generated/predictions/prediction_record.dart'
    as _i9onk88r;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'predictions/augmentation_response.dart' as _ikbwaeuj;
import 'predictions/augmented_variation.dart' as _imjzcu8d;
import 'predictions/delete_history_result.dart' as _ip751wpo;
import 'predictions/prediction_api_exception.dart' as _imd5pemu;
import 'predictions/prediction_record.dart' as _i6gss2pz;
import 'predictions/prediction_response.dart' as _i8sr8rmb;
import 'predictions/stored_image_payload.dart' as _igyef3t0;
export 'greetings/greeting.dart';
export 'predictions/augmentation_response.dart';
export 'predictions/augmented_variation.dart';
export 'predictions/delete_history_result.dart';
export 'predictions/prediction_api_exception.dart';
export 'predictions/prediction_record.dart';
export 'predictions/prediction_response.dart';
export 'predictions/stored_image_payload.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ikbwaeuj.AugmentationResponse>,
          _is.getType<_imjzcu8d.AugmentedVariation>,
          _is.getType<_ip751wpo.DeleteHistoryResult>,
          _is.getType<_imd5pemu.PredictionApiException>,
          _is.getType<_i6gss2pz.PredictionRecord>,
          _is.getType<_i8sr8rmb.PredictionResponse>,
          _is.getType<_igyef3t0.StoredImagePayload>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_ikbwaeuj.AugmentationResponse?>,
          _is.getType<_imjzcu8d.AugmentedVariation?>,
          _is.getType<_ip751wpo.DeleteHistoryResult?>,
          _is.getType<_imd5pemu.PredictionApiException?>,
          _is.getType<_i6gss2pz.PredictionRecord?>,
          _is.getType<_i8sr8rmb.PredictionResponse?>,
          _is.getType<_igyef3t0.StoredImagePayload?>,
          _is.getType<List<_imjzcu8d.AugmentedVariation>>,
          _is.getType<List<String>>,
          _is.getType<List<_i9onk88r.PredictionRecord>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'Greeting',
          'AugmentationResponse',
          'AugmentedVariation',
          'DeleteHistoryResult',
          'PredictionApiException',
          'PredictionRecord',
          'PredictionResponse',
          'StoredImagePayload',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'prediction_record',
      dartName: 'PredictionRecord',
      schema: 'public',
      module: 'skinaugmentpro',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'userId',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'predictedLabel',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'confidence',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'scoreAcne',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'scoreBlackheads',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'scoreDarkSpots',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'scorePores',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'scoreWrinkles',
          columnType: _isp.ColumnType.doublePrecision,
          isNullable: false,
          dartType: 'double',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'consentToSavePhoto',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'originalImagePath',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'heatmapImagePath',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'originalMimeType',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'targetLayer',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'prediction_user_created_idx',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _ikbwaeuj.AugmentationResponse) {
      return _ikbwaeuj.AugmentationResponse.fromJson(data) as T;
    }
    if (t == _imjzcu8d.AugmentedVariation) {
      return _imjzcu8d.AugmentedVariation.fromJson(data) as T;
    }
    if (t == _ip751wpo.DeleteHistoryResult) {
      return _ip751wpo.DeleteHistoryResult.fromJson(data) as T;
    }
    if (t == _imd5pemu.PredictionApiException) {
      return _imd5pemu.PredictionApiException.fromJson(data) as T;
    }
    if (t == _i6gss2pz.PredictionRecord) {
      return _i6gss2pz.PredictionRecord.fromJson(data) as T;
    }
    if (t == _i8sr8rmb.PredictionResponse) {
      return _i8sr8rmb.PredictionResponse.fromJson(data) as T;
    }
    if (t == _igyef3t0.StoredImagePayload) {
      return _igyef3t0.StoredImagePayload.fromJson(data) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikbwaeuj.AugmentationResponse?>()) {
      return (data != null
              ? _ikbwaeuj.AugmentationResponse.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_imjzcu8d.AugmentedVariation?>()) {
      return (data != null ? _imjzcu8d.AugmentedVariation.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ip751wpo.DeleteHistoryResult?>()) {
      return (data != null
              ? _ip751wpo.DeleteHistoryResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_imd5pemu.PredictionApiException?>()) {
      return (data != null
              ? _imd5pemu.PredictionApiException.fromJson(data)
              : null)
          as T;
    }
    if (t == _is.getType<_i6gss2pz.PredictionRecord?>()) {
      return (data != null ? _i6gss2pz.PredictionRecord.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8sr8rmb.PredictionResponse?>()) {
      return (data != null ? _i8sr8rmb.PredictionResponse.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_igyef3t0.StoredImagePayload?>()) {
      return (data != null ? _igyef3t0.StoredImagePayload.fromJson(data) : null)
          as T;
    }
    if (t == List<_imjzcu8d.AugmentedVariation>) {
      return (data as List)
              .map((e) => deserialize<_imjzcu8d.AugmentedVariation>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i9onk88r.PredictionRecord>) {
      return (data as List)
              .map((e) => deserialize<_i9onk88r.PredictionRecord>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _izw8z7ou.Greeting => 'Greeting',
      _ikbwaeuj.AugmentationResponse => 'AugmentationResponse',
      _imjzcu8d.AugmentedVariation => 'AugmentedVariation',
      _ip751wpo.DeleteHistoryResult => 'DeleteHistoryResult',
      _imd5pemu.PredictionApiException => 'PredictionApiException',
      _i6gss2pz.PredictionRecord => 'PredictionRecord',
      _i8sr8rmb.PredictionResponse => 'PredictionResponse',
      _igyef3t0.StoredImagePayload => 'StoredImagePayload',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'skinaugmentpro.',
        '',
      );
    }

    switch (data) {
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _ikbwaeuj.AugmentationResponse():
        return 'AugmentationResponse';
      case _imjzcu8d.AugmentedVariation():
        return 'AugmentedVariation';
      case _ip751wpo.DeleteHistoryResult():
        return 'DeleteHistoryResult';
      case _imd5pemu.PredictionApiException():
        return 'PredictionApiException';
      case _i6gss2pz.PredictionRecord():
        return 'PredictionRecord';
      case _i8sr8rmb.PredictionResponse():
        return 'PredictionResponse';
      case _igyef3t0.StoredImagePayload():
        return 'StoredImagePayload';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'AugmentationResponse') {
      return deserialize<_ikbwaeuj.AugmentationResponse>(data['data']);
    }
    if (dataClassName == 'AugmentedVariation') {
      return deserialize<_imjzcu8d.AugmentedVariation>(data['data']);
    }
    if (dataClassName == 'DeleteHistoryResult') {
      return deserialize<_ip751wpo.DeleteHistoryResult>(data['data']);
    }
    if (dataClassName == 'PredictionApiException') {
      return deserialize<_imd5pemu.PredictionApiException>(data['data']);
    }
    if (dataClassName == 'PredictionRecord') {
      return deserialize<_i6gss2pz.PredictionRecord>(data['data']);
    }
    if (dataClassName == 'PredictionResponse') {
      return deserialize<_i8sr8rmb.PredictionResponse>(data['data']);
    }
    if (dataClassName == 'StoredImagePayload') {
      return deserialize<_igyef3t0.StoredImagePayload>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('skinaugmentpro', this);
    _iacs.Protocol().registerHostProtocol('skinaugmentpro', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i6gss2pz.PredictionRecord:
        return _i6gss2pz.PredictionRecord.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

  @override
  String getModuleName() => 'skinaugmentpro';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
