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
import 'package:torchtogether_server/src/generated/game/match_summary.dart'
    as _iv83ttcf;
import 'game/archived_stats.dart' as _ig6nncvq;
import 'game/clue_contributor.dart' as _iq7x6b08;
import 'game/clue_discovery.dart' as _i4v36zzp;
import 'game/host_frame.dart' as _i05fuect;
import 'game/host_ticket.dart' as _izyq2vvj;
import 'game/join_ticket.dart' as _iib7hwgf;
import 'game/lifetime_stats.dart' as _inzey7jv;
import 'game/match_seat.dart' as _ii5usklt;
import 'game/match_summary.dart' as _il4v0ysm;
import 'game/player_connection.dart' as _ixz6xyqr;
import 'game/player_profile.dart' as _ijg5ukk9;
import 'game/player_stats.dart' as _i6t4kjf8;
import 'game/room_exception.dart' as _iwgi23nq;
import 'game/room_member.dart' as _ielulgqi;
import 'game/round_record.dart' as _ix2y3x1i;
import 'game/round_score.dart' as _i0jlzsnb;
import 'game/saved_room.dart' as _id73kcbq;
import 'game/security_event.dart' as _i17nrkje;
import 'game/torch_state.dart' as _iptw9x8t;
import 'game/visible_clue.dart' as _ide32ftr;
import 'greetings/greeting.dart' as _izw8z7ou;
export 'game/archived_stats.dart';
export 'game/clue_contributor.dart';
export 'game/clue_discovery.dart';
export 'game/host_frame.dart';
export 'game/host_ticket.dart';
export 'game/join_ticket.dart';
export 'game/lifetime_stats.dart';
export 'game/match_seat.dart';
export 'game/match_summary.dart';
export 'game/player_connection.dart';
export 'game/player_profile.dart';
export 'game/player_stats.dart';
export 'game/room_exception.dart';
export 'game/room_member.dart';
export 'game/round_record.dart';
export 'game/round_score.dart';
export 'game/saved_room.dart';
export 'game/security_event.dart';
export 'game/torch_state.dart';
export 'game/visible_clue.dart';
export 'greetings/greeting.dart';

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
          _is.getType<_ig6nncvq.ArchivedStats>,
          _is.getType<_iq7x6b08.ClueContributor>,
          _is.getType<_i4v36zzp.ClueDiscovery>,
          _is.getType<_i05fuect.HostFrame>,
          _is.getType<_izyq2vvj.HostTicket>,
          _is.getType<_iib7hwgf.JoinTicket>,
          _is.getType<_inzey7jv.LifetimeStats>,
          _is.getType<_ii5usklt.MatchSeat>,
          _is.getType<_il4v0ysm.MatchSummary>,
          _is.getType<_ixz6xyqr.PlayerConnection>,
          _is.getType<_ijg5ukk9.PlayerProfile>,
          _is.getType<_i6t4kjf8.PlayerStats>,
          _is.getType<_iwgi23nq.RoomException>,
          _is.getType<_ielulgqi.RoomMember>,
          _is.getType<_ix2y3x1i.RoundRecord>,
          _is.getType<_i0jlzsnb.RoundScore>,
          _is.getType<_id73kcbq.SavedRoom>,
          _is.getType<_i17nrkje.SecurityEvent>,
          _is.getType<_iptw9x8t.TorchState>,
          _is.getType<_ide32ftr.VisibleClue>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_ig6nncvq.ArchivedStats?>,
          _is.getType<_iq7x6b08.ClueContributor?>,
          _is.getType<_i4v36zzp.ClueDiscovery?>,
          _is.getType<_i05fuect.HostFrame?>,
          _is.getType<_izyq2vvj.HostTicket?>,
          _is.getType<_iib7hwgf.JoinTicket?>,
          _is.getType<_inzey7jv.LifetimeStats?>,
          _is.getType<_ii5usklt.MatchSeat?>,
          _is.getType<_il4v0ysm.MatchSummary?>,
          _is.getType<_ixz6xyqr.PlayerConnection?>,
          _is.getType<_ijg5ukk9.PlayerProfile?>,
          _is.getType<_i6t4kjf8.PlayerStats?>,
          _is.getType<_iwgi23nq.RoomException?>,
          _is.getType<_ielulgqi.RoomMember?>,
          _is.getType<_ix2y3x1i.RoundRecord?>,
          _is.getType<_i0jlzsnb.RoundScore?>,
          _is.getType<_id73kcbq.SavedRoom?>,
          _is.getType<_i17nrkje.SecurityEvent?>,
          _is.getType<_iptw9x8t.TorchState?>,
          _is.getType<_ide32ftr.VisibleClue?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<List<_iptw9x8t.TorchState>>,
          _is.getType<List<_ide32ftr.VisibleClue>>,
          _is.getType<List<String>>,
          _is.getType<List<int>>,
          _is.getType<List<_iv83ttcf.MatchSummary>>,
          _is.getType<List<String>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
        ],
        classNames: const [
          'ArchivedStats',
          'ClueContributor',
          'ClueDiscovery',
          'HostFrame',
          'HostTicket',
          'JoinTicket',
          'LifetimeStats',
          'MatchSeat',
          'MatchSummary',
          'PlayerConnection',
          'PlayerProfile',
          'PlayerStats',
          'RoomException',
          'RoomMember',
          'RoundRecord',
          'RoundScore',
          'SavedRoom',
          'SecurityEvent',
          'TorchState',
          'VisibleClue',
          'Greeting',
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
      name: 'torch_clue_contributor',
      dartName: 'ClueContributor',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'discoveryId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'seatId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_clue_contributor_fk_0',
          columns: ['discoveryId'],
          referenceTable: 'torch_clue_discovery',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_clue_contributor_fk_1',
          columns: ['seatId'],
          referenceTable: 'torch_match_seat',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_contributor_pair',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'discoveryId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'seatId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_contributor_seat',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'seatId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_clue_discovery',
      dartName: 'ClueDiscovery',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roundId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'clue',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'elapsedMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_clue_discovery_fk_0',
          columns: ['roundId'],
          referenceTable: 'torch_round',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_discovery_round',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roundId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'clue',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_match_seat',
      dartName: 'MatchSeat',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roundId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'playerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ticketDigest',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_match_seat_fk_0',
          columns: ['roundId'],
          referenceTable: 'torch_round',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_match_seat_fk_1',
          columns: ['playerId'],
          referenceTable: 'torch_player',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_seat_ticket',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ticketDigest',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_seat_player',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'playerId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roundId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_seat_round',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roundId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_member',
      dartName: 'RoomMember',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'playerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'ticketDigest',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'nickname',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'foldedName',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'color',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_member_fk_0',
          columns: ['roomId'],
          referenceTable: 'torch_room',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_member_fk_1',
          columns: ['playerId'],
          referenceTable: 'torch_player',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_member_ticket',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'ticketDigest',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_member_player',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'playerId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_member_name',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'foldedName',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_member_color',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'color',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_member_profile',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'playerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_player',
      dartName: 'PlayerProfile',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'subject',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_player_subject',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'subject',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_player_session',
      dartName: 'PlayerConnection',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'seatId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'opened',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'closed',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_player_session_fk_0',
          columns: ['seatId'],
          referenceTable: 'torch_match_seat',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_session_seat',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'seatId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_session_open',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'closed',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'opened',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_player_stats',
      dartName: 'ArchivedStats',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'playerId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'matches',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'wins',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'totalPoints',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'cluesFound',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'bestTimeMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'contributions',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'torch_player_stats_fk_0',
          columns: ['playerId'],
          referenceTable: 'torch_player',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_stats_person',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'playerId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_room',
      dartName: 'SavedRoom',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'hostDigest',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'members',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'started',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _isp.ColumnDefinition(
          name: 'expiresAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_room_code',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_room_expiry',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'expiresAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_round',
      dartName: 'RoundRecord',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'roomId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'code',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'accessDigests',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _isp.ColumnDefinition(
          name: 'deadline',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'layout',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'foundIds',
          columnType: _isp.ColumnType.json,
          isNullable: false,
          dartType: 'List<int>',
        ),
        _isp.ColumnDefinition(
          name: 'durationMs',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_round_room',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'roomId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_round_code',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'code',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'torch_round_deadline',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'deadline',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'torch_security_event',
      dartName: 'SecurityEvent',
      schema: 'public',
      module: 'torchtogether',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'occurred',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'kind',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'operation',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'torch_audit_time',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'occurred',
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

    if (t == _ig6nncvq.ArchivedStats) {
      return _ig6nncvq.ArchivedStats.fromJson(data) as T;
    }
    if (t == _iq7x6b08.ClueContributor) {
      return _iq7x6b08.ClueContributor.fromJson(data) as T;
    }
    if (t == _i4v36zzp.ClueDiscovery) {
      return _i4v36zzp.ClueDiscovery.fromJson(data) as T;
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
    if (t == _ii5usklt.MatchSeat) {
      return _ii5usklt.MatchSeat.fromJson(data) as T;
    }
    if (t == _il4v0ysm.MatchSummary) {
      return _il4v0ysm.MatchSummary.fromJson(data) as T;
    }
    if (t == _ixz6xyqr.PlayerConnection) {
      return _ixz6xyqr.PlayerConnection.fromJson(data) as T;
    }
    if (t == _ijg5ukk9.PlayerProfile) {
      return _ijg5ukk9.PlayerProfile.fromJson(data) as T;
    }
    if (t == _i6t4kjf8.PlayerStats) {
      return _i6t4kjf8.PlayerStats.fromJson(data) as T;
    }
    if (t == _iwgi23nq.RoomException) {
      return _iwgi23nq.RoomException.fromJson(data) as T;
    }
    if (t == _ielulgqi.RoomMember) {
      return _ielulgqi.RoomMember.fromJson(data) as T;
    }
    if (t == _ix2y3x1i.RoundRecord) {
      return _ix2y3x1i.RoundRecord.fromJson(data) as T;
    }
    if (t == _i0jlzsnb.RoundScore) {
      return _i0jlzsnb.RoundScore.fromJson(data) as T;
    }
    if (t == _id73kcbq.SavedRoom) {
      return _id73kcbq.SavedRoom.fromJson(data) as T;
    }
    if (t == _i17nrkje.SecurityEvent) {
      return _i17nrkje.SecurityEvent.fromJson(data) as T;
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
    if (t == _is.getType<_ig6nncvq.ArchivedStats?>()) {
      return (data != null ? _ig6nncvq.ArchivedStats.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iq7x6b08.ClueContributor?>()) {
      return (data != null ? _iq7x6b08.ClueContributor.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i4v36zzp.ClueDiscovery?>()) {
      return (data != null ? _i4v36zzp.ClueDiscovery.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i05fuect.HostFrame?>()) {
      return (data != null ? _i05fuect.HostFrame.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izyq2vvj.HostTicket?>()) {
      return (data != null ? _izyq2vvj.HostTicket.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iib7hwgf.JoinTicket?>()) {
      return (data != null ? _iib7hwgf.JoinTicket.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_inzey7jv.LifetimeStats?>()) {
      return (data != null ? _inzey7jv.LifetimeStats.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ii5usklt.MatchSeat?>()) {
      return (data != null ? _ii5usklt.MatchSeat.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_il4v0ysm.MatchSummary?>()) {
      return (data != null ? _il4v0ysm.MatchSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ixz6xyqr.PlayerConnection?>()) {
      return (data != null ? _ixz6xyqr.PlayerConnection.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ijg5ukk9.PlayerProfile?>()) {
      return (data != null ? _ijg5ukk9.PlayerProfile.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i6t4kjf8.PlayerStats?>()) {
      return (data != null ? _i6t4kjf8.PlayerStats.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iwgi23nq.RoomException?>()) {
      return (data != null ? _iwgi23nq.RoomException.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ielulgqi.RoomMember?>()) {
      return (data != null ? _ielulgqi.RoomMember.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ix2y3x1i.RoundRecord?>()) {
      return (data != null ? _ix2y3x1i.RoundRecord.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0jlzsnb.RoundScore?>()) {
      return (data != null ? _i0jlzsnb.RoundScore.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_id73kcbq.SavedRoom?>()) {
      return (data != null ? _id73kcbq.SavedRoom.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i17nrkje.SecurityEvent?>()) {
      return (data != null ? _i17nrkje.SecurityEvent.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iptw9x8t.TorchState?>()) {
      return (data != null ? _iptw9x8t.TorchState.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ide32ftr.VisibleClue?>()) {
      return (data != null ? _ide32ftr.VisibleClue.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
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
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_iv83ttcf.MatchSummary>) {
      return (data as List)
              .map((e) => deserialize<_iv83ttcf.MatchSummary>(e))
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _ig6nncvq.ArchivedStats => 'ArchivedStats',
      _iq7x6b08.ClueContributor => 'ClueContributor',
      _i4v36zzp.ClueDiscovery => 'ClueDiscovery',
      _i05fuect.HostFrame => 'HostFrame',
      _izyq2vvj.HostTicket => 'HostTicket',
      _iib7hwgf.JoinTicket => 'JoinTicket',
      _inzey7jv.LifetimeStats => 'LifetimeStats',
      _ii5usklt.MatchSeat => 'MatchSeat',
      _il4v0ysm.MatchSummary => 'MatchSummary',
      _ixz6xyqr.PlayerConnection => 'PlayerConnection',
      _ijg5ukk9.PlayerProfile => 'PlayerProfile',
      _i6t4kjf8.PlayerStats => 'PlayerStats',
      _iwgi23nq.RoomException => 'RoomException',
      _ielulgqi.RoomMember => 'RoomMember',
      _ix2y3x1i.RoundRecord => 'RoundRecord',
      _i0jlzsnb.RoundScore => 'RoundScore',
      _id73kcbq.SavedRoom => 'SavedRoom',
      _i17nrkje.SecurityEvent => 'SecurityEvent',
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
      case _ig6nncvq.ArchivedStats():
        return 'ArchivedStats';
      case _iq7x6b08.ClueContributor():
        return 'ClueContributor';
      case _i4v36zzp.ClueDiscovery():
        return 'ClueDiscovery';
      case _i05fuect.HostFrame():
        return 'HostFrame';
      case _izyq2vvj.HostTicket():
        return 'HostTicket';
      case _iib7hwgf.JoinTicket():
        return 'JoinTicket';
      case _inzey7jv.LifetimeStats():
        return 'LifetimeStats';
      case _ii5usklt.MatchSeat():
        return 'MatchSeat';
      case _il4v0ysm.MatchSummary():
        return 'MatchSummary';
      case _ixz6xyqr.PlayerConnection():
        return 'PlayerConnection';
      case _ijg5ukk9.PlayerProfile():
        return 'PlayerProfile';
      case _i6t4kjf8.PlayerStats():
        return 'PlayerStats';
      case _iwgi23nq.RoomException():
        return 'RoomException';
      case _ielulgqi.RoomMember():
        return 'RoomMember';
      case _ix2y3x1i.RoundRecord():
        return 'RoundRecord';
      case _i0jlzsnb.RoundScore():
        return 'RoundScore';
      case _id73kcbq.SavedRoom():
        return 'SavedRoom';
      case _i17nrkje.SecurityEvent():
        return 'SecurityEvent';
      case _iptw9x8t.TorchState():
        return 'TorchState';
      case _ide32ftr.VisibleClue():
        return 'VisibleClue';
      case _izw8z7ou.Greeting():
        return 'Greeting';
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
    if (dataClassName == 'ArchivedStats') {
      return deserialize<_ig6nncvq.ArchivedStats>(data['data']);
    }
    if (dataClassName == 'ClueContributor') {
      return deserialize<_iq7x6b08.ClueContributor>(data['data']);
    }
    if (dataClassName == 'ClueDiscovery') {
      return deserialize<_i4v36zzp.ClueDiscovery>(data['data']);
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
    if (dataClassName == 'MatchSeat') {
      return deserialize<_ii5usklt.MatchSeat>(data['data']);
    }
    if (dataClassName == 'MatchSummary') {
      return deserialize<_il4v0ysm.MatchSummary>(data['data']);
    }
    if (dataClassName == 'PlayerConnection') {
      return deserialize<_ixz6xyqr.PlayerConnection>(data['data']);
    }
    if (dataClassName == 'PlayerProfile') {
      return deserialize<_ijg5ukk9.PlayerProfile>(data['data']);
    }
    if (dataClassName == 'PlayerStats') {
      return deserialize<_i6t4kjf8.PlayerStats>(data['data']);
    }
    if (dataClassName == 'RoomException') {
      return deserialize<_iwgi23nq.RoomException>(data['data']);
    }
    if (dataClassName == 'RoomMember') {
      return deserialize<_ielulgqi.RoomMember>(data['data']);
    }
    if (dataClassName == 'RoundRecord') {
      return deserialize<_ix2y3x1i.RoundRecord>(data['data']);
    }
    if (dataClassName == 'RoundScore') {
      return deserialize<_i0jlzsnb.RoundScore>(data['data']);
    }
    if (dataClassName == 'SavedRoom') {
      return deserialize<_id73kcbq.SavedRoom>(data['data']);
    }
    if (dataClassName == 'SecurityEvent') {
      return deserialize<_i17nrkje.SecurityEvent>(data['data']);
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
    _iais.Protocol().registerHostProtocol('torchtogether', this);
    _iacs.Protocol().registerHostProtocol('torchtogether', this);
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
      case _ig6nncvq.ArchivedStats:
        return _ig6nncvq.ArchivedStats.t;
      case _iq7x6b08.ClueContributor:
        return _iq7x6b08.ClueContributor.t;
      case _i4v36zzp.ClueDiscovery:
        return _i4v36zzp.ClueDiscovery.t;
      case _ii5usklt.MatchSeat:
        return _ii5usklt.MatchSeat.t;
      case _ixz6xyqr.PlayerConnection:
        return _ixz6xyqr.PlayerConnection.t;
      case _ijg5ukk9.PlayerProfile:
        return _ijg5ukk9.PlayerProfile.t;
      case _ielulgqi.RoomMember:
        return _ielulgqi.RoomMember.t;
      case _ix2y3x1i.RoundRecord:
        return _ix2y3x1i.RoundRecord.t;
      case _id73kcbq.SavedRoom:
        return _id73kcbq.SavedRoom.t;
      case _i17nrkje.SecurityEvent:
        return _i17nrkje.SecurityEvent.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
