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

abstract class PlayerConnection
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  PlayerConnection._({
    this.id,
    required this.seatId,
    required this.opened,
    this.closed,
    required this.reason,
  });

  factory PlayerConnection({
    int? id,
    required int seatId,
    required DateTime opened,
    DateTime? closed,
    required String reason,
  }) = _PlayerConnectionImpl;

  factory PlayerConnection.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerConnection(
      id: jsonSerialization['id'] as int?,
      seatId: jsonSerialization['seatId'] as int,
      opened: _is.DateTimeJsonExtension.fromJson(jsonSerialization['opened']),
      closed: jsonSerialization['closed'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['closed']),
      reason: jsonSerialization['reason'] as String,
    );
  }

  static final t = PlayerConnectionTable();

  static const db = PlayerConnectionRepository._();

  @override
  int? id;

  int seatId;

  DateTime opened;

  DateTime? closed;

  String reason;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [PlayerConnection]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  PlayerConnection copyWith({
    int? id,
    int? seatId,
    DateTime? opened,
    DateTime? closed = const _is.$UndefinedDateTime(),
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerConnection',
      if (id != null) 'id': id,
      'seatId': seatId,
      'opened': opened.toJson(),
      if (closed != null) 'closed': closed?.toJson(),
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static PlayerConnectionInclude include() {
    return PlayerConnectionInclude._();
  }

  static PlayerConnectionIncludeList includeList({
    _is.WhereExpressionBuilder<PlayerConnectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    PlayerConnectionInclude? include,
  }) {
    return PlayerConnectionIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _PlayerConnectionImpl extends PlayerConnection {
  _PlayerConnectionImpl({
    int? id,
    required int seatId,
    required DateTime opened,
    DateTime? closed,
    required String reason,
  }) : super._(
         id: id,
         seatId: seatId,
         opened: opened,
         closed: closed,
         reason: reason,
       );

  /// Returns a shallow copy of this [PlayerConnection]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  PlayerConnection copyWith({
    Object? id = _Undefined,
    int? seatId,
    DateTime? opened,
    DateTime? closed = const _is.$UndefinedDateTime(),
    String? reason,
  }) {
    return PlayerConnection(
      id: id is int? ? id : this.id,
      seatId: seatId ?? this.seatId,
      opened: opened ?? this.opened,
      closed: closed is _is.UndefinedSentinel ? this.closed : closed,
      reason: reason ?? this.reason,
    );
  }
}

class PlayerConnectionUpdateTable
    extends _is.UpdateTable<PlayerConnectionTable> {
  PlayerConnectionUpdateTable(super.table);

  _is.ColumnValue<int, int> seatId(int value) => _is.ColumnValue(
    table.seatId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> opened(DateTime value) => _is.ColumnValue(
    table.opened,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> closed(DateTime? value) =>
      _is.ColumnValue(
        table.closed,
        value,
      );

  _is.ColumnValue<String, String> reason(String value) => _is.ColumnValue(
    table.reason,
    value,
  );
}

class PlayerConnectionTable extends _is.Table<int?> {
  PlayerConnectionTable({super.tableRelation})
    : super(tableName: 'torch_player_session') {
    updateTable = PlayerConnectionUpdateTable(this);
    seatId = _is.ColumnInt(
      'seatId',
      this,
    );
    opened = _is.ColumnDateTime(
      'opened',
      this,
    );
    closed = _is.ColumnDateTime(
      'closed',
      this,
    );
    reason = _is.ColumnString(
      'reason',
      this,
    );
  }

  late final PlayerConnectionUpdateTable updateTable;

  late final _is.ColumnInt seatId;

  late final _is.ColumnDateTime opened;

  late final _is.ColumnDateTime closed;

  late final _is.ColumnString reason;

  @override
  List<_is.Column> get columns => [
    id,
    seatId,
    opened,
    closed,
    reason,
  ];
}

class PlayerConnectionInclude extends _is.IncludeObject {
  PlayerConnectionInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => PlayerConnection.t;
}

class PlayerConnectionIncludeList extends _is.IncludeList {
  PlayerConnectionIncludeList._({
    _is.WhereExpressionBuilder<PlayerConnectionTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(PlayerConnection.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => PlayerConnection.t;
}

class PlayerConnectionRepository {
  const PlayerConnectionRepository._();

  /// Returns a list of [PlayerConnection]s matching the given query parameters.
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
  Future<List<PlayerConnection>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerConnectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<PlayerConnection>(
      where: where?.call(PlayerConnection.t),
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [PlayerConnection]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `PlayerConnection.t`.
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
  _ida.Stream<List<PlayerConnection>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerConnectionTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<PlayerConnection>(
      where: where?.call(PlayerConnection.t),
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [PlayerConnection] matching the given query parameters.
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
  Future<PlayerConnection?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerConnectionTable>? where,
    int? offset,
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<PlayerConnection>(
      where: where?.call(PlayerConnection.t),
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [PlayerConnection] by its [id] or null if no such row exists.
  Future<PlayerConnection?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<PlayerConnection>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [PlayerConnection]s in the list and returns the inserted rows.
  ///
  /// The returned [PlayerConnection]s will have their `id` fields set.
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
  Future<List<PlayerConnection>> insert(
    _is.DatabaseSession session,
    List<PlayerConnection> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<PlayerConnection>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [PlayerConnection] and returns the inserted row.
  ///
  /// The returned [PlayerConnection] will have its `id` field set.
  Future<PlayerConnection> insertRow(
    _is.DatabaseSession session,
    PlayerConnection row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<PlayerConnection>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [PlayerConnection]s in the list and returns the resulting rows.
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
  /// The returned [PlayerConnection]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerConnection>> upsert(
    _is.DatabaseSession session,
    List<PlayerConnection> rows, {
    required _is.ColumnSelections<PlayerConnectionTable> conflictColumns,
    _is.ColumnSelections<PlayerConnectionTable>? updateColumns,
    _is.WhereExpressionBuilder<PlayerConnectionTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<PlayerConnection>(
      rows,
      conflictColumns: conflictColumns(PlayerConnection.t),
      updateColumns: updateColumns?.call(PlayerConnection.t),
      updateWhere: updateWhere?.call(PlayerConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [PlayerConnection] and returns the resulting row.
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
  /// The returned [PlayerConnection] will have its `id` field set.
  Future<PlayerConnection?> upsertRow(
    _is.DatabaseSession session,
    PlayerConnection row, {
    required _is.ColumnSelections<PlayerConnectionTable> conflictColumns,
    _is.ColumnSelections<PlayerConnectionTable>? updateColumns,
    _is.WhereExpressionBuilder<PlayerConnectionTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<PlayerConnection>(
      row,
      conflictColumns: conflictColumns(PlayerConnection.t),
      updateColumns: updateColumns?.call(PlayerConnection.t),
      updateWhere: updateWhere?.call(PlayerConnection.t),
      transaction: transaction,
    );
  }

  /// Updates all [PlayerConnection]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerConnection>> update(
    _is.DatabaseSession session,
    List<PlayerConnection> rows, {
    _is.ColumnSelections<PlayerConnectionTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<PlayerConnection>(
      rows,
      columns: columns?.call(PlayerConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [PlayerConnection]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<PlayerConnection> updateRow(
    _is.DatabaseSession session,
    PlayerConnection row, {
    _is.ColumnSelections<PlayerConnectionTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<PlayerConnection>(
      row,
      columns: columns?.call(PlayerConnection.t),
      transaction: transaction,
    );
  }

  /// Updates a single [PlayerConnection] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<PlayerConnection?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<PlayerConnectionUpdateTable>
    columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<PlayerConnection>(
      id,
      columnValues: columnValues(PlayerConnection.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [PlayerConnection]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<PlayerConnection>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<PlayerConnectionUpdateTable>
    columnValues,
    required _is.WhereExpressionBuilder<PlayerConnectionTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<PlayerConnection>(
      columnValues: columnValues(PlayerConnection.t.updateTable),
      where: where(PlayerConnection.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [PlayerConnection]s in the list and returns the deleted rows.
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
  Future<List<PlayerConnection>> delete(
    _is.DatabaseSession session,
    List<PlayerConnection> rows, {
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<PlayerConnection>(
      rows,
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [PlayerConnection].
  Future<PlayerConnection> deleteRow(
    _is.DatabaseSession session,
    PlayerConnection row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<PlayerConnection>(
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
  Future<List<PlayerConnection>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlayerConnectionTable> where,
    _is.OrderByBuilder<PlayerConnectionTable>? orderBy,
    _is.OrderByListBuilder<PlayerConnectionTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<PlayerConnection>(
      where: where(PlayerConnection.t),
      orderBy: orderBy?.call(PlayerConnection.t),
      orderByList: orderByList?.call(PlayerConnection.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<PlayerConnectionTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<PlayerConnection>(
      where: where?.call(PlayerConnection.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [PlayerConnection] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<PlayerConnectionTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<PlayerConnection>(
      where: where(PlayerConnection.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
