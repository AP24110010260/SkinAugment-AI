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
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:skinaugmentpro_client/src/protocol/predictions/prediction_record.dart'
    as _i56odzqn;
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
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_ikbwaeuj.AugmentationResponse>,
          _isc.getType<_imjzcu8d.AugmentedVariation>,
          _isc.getType<_ip751wpo.DeleteHistoryResult>,
          _isc.getType<_imd5pemu.PredictionApiException>,
          _isc.getType<_i6gss2pz.PredictionRecord>,
          _isc.getType<_i8sr8rmb.PredictionResponse>,
          _isc.getType<_igyef3t0.StoredImagePayload>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_ikbwaeuj.AugmentationResponse?>,
          _isc.getType<_imjzcu8d.AugmentedVariation?>,
          _isc.getType<_ip751wpo.DeleteHistoryResult?>,
          _isc.getType<_imd5pemu.PredictionApiException?>,
          _isc.getType<_i6gss2pz.PredictionRecord?>,
          _isc.getType<_i8sr8rmb.PredictionResponse?>,
          _isc.getType<_igyef3t0.StoredImagePayload?>,
          _isc.getType<List<_imjzcu8d.AugmentedVariation>>,
          _isc.getType<List<String>>,
          _isc.getType<List<_i56odzqn.PredictionRecord>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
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

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikbwaeuj.AugmentationResponse?>()) {
      return (data != null
              ? _ikbwaeuj.AugmentationResponse.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_imjzcu8d.AugmentedVariation?>()) {
      return (data != null ? _imjzcu8d.AugmentedVariation.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ip751wpo.DeleteHistoryResult?>()) {
      return (data != null
              ? _ip751wpo.DeleteHistoryResult.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_imd5pemu.PredictionApiException?>()) {
      return (data != null
              ? _imd5pemu.PredictionApiException.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_i6gss2pz.PredictionRecord?>()) {
      return (data != null ? _i6gss2pz.PredictionRecord.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i8sr8rmb.PredictionResponse?>()) {
      return (data != null ? _i8sr8rmb.PredictionResponse.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_igyef3t0.StoredImagePayload?>()) {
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
    if (t == List<_i56odzqn.PredictionRecord>) {
      return (data as List)
              .map((e) => deserialize<_i56odzqn.PredictionRecord>(e))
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
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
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
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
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
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('skinaugmentpro', this);
    _iacc.Protocol().registerHostProtocol('skinaugmentpro', this);
  }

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
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
