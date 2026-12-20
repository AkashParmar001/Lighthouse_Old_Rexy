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
import 'package:torchtogether_client/src/protocol/game/match_summary.dart'
    as _iyprti6o;
import 'game/host_frame.dart' as _i05fuect;
import 'game/host_ticket.dart' as _izyq2vvj;
import 'game/join_ticket.dart' as _iib7hwgf;
import 'game/lifetime_stats.dart' as _inzey7jv;
import 'game/match_summary.dart' as _il4v0ysm;
import 'game/player_stats.dart' as _i6t4kjf8;
import 'game/room_exception.dart' as _iwgi23nq;
import 'game/round_score.dart' as _i0jlzsnb;
import 'game/torch_state.dart' as _iptw9x8t;
import 'game/visible_clue.dart' as _ide32ftr;
import 'greetings/greeting.dart' as _izw8z7ou;
export 'game/host_frame.dart';
export 'game/host_ticket.dart';
export 'game/join_ticket.dart';
export 'game/lifetime_stats.dart';
export 'game/match_summary.dart';
export 'game/player_stats.dart';
export 'game/room_exception.dart';
export 'game/round_score.dart';
export 'game/torch_state.dart';
export 'game/visible_clue.dart';
export 'greetings/greeting.dart';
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
          _isc.getType<_i05fuect.HostFrame>,
          _isc.getType<_izyq2vvj.HostTicket>,
          _isc.getType<_iib7hwgf.JoinTicket>,
          _isc.getType<_inzey7jv.LifetimeStats>,
          _isc.getType<_il4v0ysm.MatchSummary>,
          _isc.getType<_i6t4kjf8.PlayerStats>,
          _isc.getType<_iwgi23nq.RoomException>,
          _isc.getType<_i0jlzsnb.RoundScore>,
          _isc.getType<_iptw9x8t.TorchState>,
          _isc.getType<_ide32ftr.VisibleClue>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_i05fuect.HostFrame?>,
          _isc.getType<_izyq2vvj.HostTicket?>,
          _isc.getType<_iib7hwgf.JoinTicket?>,
          _isc.getType<_inzey7jv.LifetimeStats?>,
          _isc.getType<_il4v0ysm.MatchSummary?>,
          _isc.getType<_i6t4kjf8.PlayerStats?>,
          _isc.getType<_iwgi23nq.RoomException?>,
          _isc.getType<_i0jlzsnb.RoundScore?>,
          _isc.getType<_iptw9x8t.TorchState?>,
          _isc.getType<_ide32ftr.VisibleClue?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<List<_iptw9x8t.TorchState>>,
          _isc.getType<List<_ide32ftr.VisibleClue>>,
          _isc.getType<List<_iyprti6o.MatchSummary>>,
          _isc.getType<List<String>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'HostFrame',
          'HostTicket',
          'JoinTicket',
          'LifetimeStats',
          'MatchSummary',
          'PlayerStats',
          'RoomException',
          'RoundScore',
          'TorchState',
          'VisibleClue',
          'Greeting',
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

    if (t == _i05fuect.HostFrame) {
      return _i05fuect.HostFrame.fromJson(data) as T;
    }
    if (t == _izyq2vvj.HostTicket) {
      return _izyq2vvj.HostTicket.fromJson(data) as T;
    }
    if (t == _iib7hwgf.JoinTicket) {
      return _iib7hwgf.JoinTicket.fromJson(data) as T;
    }
    if (t == _inzey7jv.LifetimeStats) {
      return _inzey7jv.LifetimeStats.fromJson(data) as T;
    }
    if (t == _il4v0ysm.MatchSummary) {
      return _il4v0ysm.MatchSummary.fromJson(data) as T;
    }
    if (t == _i6t4kjf8.PlayerStats) {
      return _i6t4kjf8.PlayerStats.fromJson(data) as T;
    }
    if (t == _iwgi23nq.RoomException) {
      return _iwgi23nq.RoomException.fromJson(data) as T;
    }
    if (t == _i0jlzsnb.RoundScore) {
      return _i0jlzsnb.RoundScore.fromJson(data) as T;
    }
    if (t == _iptw9x8t.TorchState) {
      return _iptw9x8t.TorchState.fromJson(data) as T;
    }
    if (t == _ide32ftr.VisibleClue) {
      return _ide32ftr.VisibleClue.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _isc.getType<_i05fuect.HostFrame?>()) {
      return (data != null ? _i05fuect.HostFrame.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izyq2vvj.HostTicket?>()) {
      return (data != null ? _izyq2vvj.HostTicket.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iib7hwgf.JoinTicket?>()) {
      return (data != null ? _iib7hwgf.JoinTicket.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_inzey7jv.LifetimeStats?>()) {
      return (data != null ? _inzey7jv.LifetimeStats.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_il4v0ysm.MatchSummary?>()) {
      return (data != null ? _il4v0ysm.MatchSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i6t4kjf8.PlayerStats?>()) {
      return (data != null ? _i6t4kjf8.PlayerStats.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iwgi23nq.RoomException?>()) {
      return (data != null ? _iwgi23nq.RoomException.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0jlzsnb.RoundScore?>()) {
      return (data != null ? _i0jlzsnb.RoundScore.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iptw9x8t.TorchState?>()) {
      return (data != null ? _iptw9x8t.TorchState.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ide32ftr.VisibleClue?>()) {
      return (data != null ? _ide32ftr.VisibleClue.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == List<_iptw9x8t.TorchState>) {
      return (data as List)
              .map((e) => deserialize<_iptw9x8t.TorchState>(e))
              .toList()
          as T;
    }
    if (t == List<_ide32ftr.VisibleClue>) {
      return (data as List)
              .map((e) => deserialize<_ide32ftr.VisibleClue>(e))
              .toList()
          as T;
    }
    if (t == List<_iyprti6o.MatchSummary>) {
      return (data as List)
              .map((e) => deserialize<_iyprti6o.MatchSummary>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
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
      _i05fuect.HostFrame => 'HostFrame',
      _izyq2vvj.HostTicket => 'HostTicket',
      _iib7hwgf.JoinTicket => 'JoinTicket',
      _inzey7jv.LifetimeStats => 'LifetimeStats',
      _il4v0ysm.MatchSummary => 'MatchSummary',
      _i6t4kjf8.PlayerStats => 'PlayerStats',
      _iwgi23nq.RoomException => 'RoomException',
      _i0jlzsnb.RoundScore => 'RoundScore',
      _iptw9x8t.TorchState => 'TorchState',
      _ide32ftr.VisibleClue => 'VisibleClue',
      _izw8z7ou.Greeting => 'Greeting',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'torchtogether.',
        '',
      );
    }

    switch (data) {
      case _i05fuect.HostFrame():
        return 'HostFrame';
      case _izyq2vvj.HostTicket():
        return 'HostTicket';
      case _iib7hwgf.JoinTicket():
        return 'JoinTicket';
      case _inzey7jv.LifetimeStats():
        return 'LifetimeStats';
      case _il4v0ysm.MatchSummary():
        return 'MatchSummary';
      case _i6t4kjf8.PlayerStats():
        return 'PlayerStats';
      case _iwgi23nq.RoomException():
        return 'RoomException';
      case _i0jlzsnb.RoundScore():
        return 'RoundScore';
      case _iptw9x8t.TorchState():
        return 'TorchState';
      case _ide32ftr.VisibleClue():
        return 'VisibleClue';
      case _izw8z7ou.Greeting():
        return 'Greeting';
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
    if (dataClassName == 'HostFrame') {
      return deserialize<_i05fuect.HostFrame>(data['data']);
    }
    if (dataClassName == 'HostTicket') {
      return deserialize<_izyq2vvj.HostTicket>(data['data']);
    }
    if (dataClassName == 'JoinTicket') {
      return deserialize<_iib7hwgf.JoinTicket>(data['data']);
    }
    if (dataClassName == 'LifetimeStats') {
      return deserialize<_inzey7jv.LifetimeStats>(data['data']);
    }
    if (dataClassName == 'MatchSummary') {
      return deserialize<_il4v0ysm.MatchSummary>(data['data']);
    }
    if (dataClassName == 'PlayerStats') {
      return deserialize<_i6t4kjf8.PlayerStats>(data['data']);
    }
    if (dataClassName == 'RoomException') {
      return deserialize<_iwgi23nq.RoomException>(data['data']);
    }
    if (dataClassName == 'RoundScore') {
      return deserialize<_i0jlzsnb.RoundScore>(data['data']);
    }
    if (dataClassName == 'TorchState') {
      return deserialize<_iptw9x8t.TorchState>(data['data']);
    }
    if (dataClassName == 'VisibleClue') {
      return deserialize<_ide32ftr.VisibleClue>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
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
    _iaic.Protocol().registerHostProtocol('torchtogether', this);
    _iacc.Protocol().registerHostProtocol('torchtogether', this);
  }

  @override
  String getModuleName() => 'torchtogether';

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
