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

abstract class ArchivedStats
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ArchivedStats._({
    this.id,
    required this.playerId,
    required this.matches,
    required this.wins,
    required this.totalPoints,
    required this.cluesFound,
    this.bestTimeMs,
    required this.contributions,
  });

  factory ArchivedStats({
    int? id,
    required int playerId,
    required int matches,
    required int wins,
    required int totalPoints,
    required int cluesFound,
    int? bestTimeMs,
    required int contributions,
  }) = _ArchivedStatsImpl;

  factory ArchivedStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return ArchivedStats(
      id: jsonSerialization['id'] as int?,
      playerId: jsonSerialization['playerId'] as int,
      matches: jsonSerialization['matches'] as int,
      wins: jsonSerialization['wins'] as int,
      totalPoints: jsonSerialization['totalPoints'] as int,
      cluesFound: jsonSerialization['cluesFound'] as int,
      bestTimeMs: jsonSerialization['bestTimeMs'] as int?,
      contributions: jsonSerialization['contributions'] as int,
    );
  }

  static final t = ArchivedStatsTable();

  static const db = ArchivedStatsRepository._();

  @override
  int? id;

  int playerId;

  int matches;

  int wins;

  int totalPoints;

  int cluesFound;

  int? bestTimeMs;

  int contributions;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ArchivedStats]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ArchivedStats copyWith({
    int? id,
    int? playerId,
    int? matches,
    int? wins,
    int? totalPoints,
    int? cluesFound,
    int? bestTimeMs,
    int? contributions,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ArchivedStats',
      if (id != null) 'id': id,
      'playerId': playerId,
      'matches': matches,
      'wins': wins,
      'totalPoints': totalPoints,
      'cluesFound': cluesFound,
      if (bestTimeMs != null) 'bestTimeMs': bestTimeMs,
      'contributions': contributions,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ArchivedStatsInclude include() {
    return ArchivedStatsInclude._();
  }

  static ArchivedStatsIncludeList includeList({
    _is.WhereExpressionBuilder<ArchivedStatsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    ArchivedStatsInclude? include,
  }) {
    return ArchivedStatsIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ArchivedStatsImpl extends ArchivedStats {
  _ArchivedStatsImpl({
    int? id,
    required int playerId,
    required int matches,
    required int wins,
    required int totalPoints,
    required int cluesFound,
    int? bestTimeMs,
    required int contributions,
  }) : super._(
         id: id,
         playerId: playerId,
         matches: matches,
         wins: wins,
         totalPoints: totalPoints,
         cluesFound: cluesFound,
         bestTimeMs: bestTimeMs,
         contributions: contributions,
       );

  /// Returns a shallow copy of this [ArchivedStats]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ArchivedStats copyWith({
    Object? id = _Undefined,
    int? playerId,
    int? matches,
    int? wins,
    int? totalPoints,
    int? cluesFound,
    Object? bestTimeMs = _Undefined,
    int? contributions,
  }) {
    return ArchivedStats(
      id: id is int? ? id : this.id,
      playerId: playerId ?? this.playerId,
      matches: matches ?? this.matches,
      wins: wins ?? this.wins,
      totalPoints: totalPoints ?? this.totalPoints,
      cluesFound: cluesFound ?? this.cluesFound,
      bestTimeMs: bestTimeMs is int? ? bestTimeMs : this.bestTimeMs,
      contributions: contributions ?? this.contributions,
    );
  }
}

class ArchivedStatsUpdateTable extends _is.UpdateTable<ArchivedStatsTable> {
  ArchivedStatsUpdateTable(super.table);

  _is.ColumnValue<int, int> playerId(int value) => _is.ColumnValue(
    table.playerId,
    value,
  );

  _is.ColumnValue<int, int> matches(int value) => _is.ColumnValue(
    table.matches,
    value,
  );

  _is.ColumnValue<int, int> wins(int value) => _is.ColumnValue(
    table.wins,
    value,
  );

  _is.ColumnValue<int, int> totalPoints(int value) => _is.ColumnValue(
    table.totalPoints,
    value,
  );

  _is.ColumnValue<int, int> cluesFound(int value) => _is.ColumnValue(
    table.cluesFound,
    value,
  );

  _is.ColumnValue<int, int> bestTimeMs(int? value) => _is.ColumnValue(
    table.bestTimeMs,
    value,
  );

  _is.ColumnValue<int, int> contributions(int value) => _is.ColumnValue(
    table.contributions,
    value,
  );
}

class ArchivedStatsTable extends _is.Table<int?> {
  ArchivedStatsTable({super.tableRelation})
    : super(tableName: 'torch_player_stats') {
    updateTable = ArchivedStatsUpdateTable(this);
    playerId = _is.ColumnInt(
      'playerId',
      this,
    );
    matches = _is.ColumnInt(
      'matches',
      this,
    );
    wins = _is.ColumnInt(
      'wins',
      this,
    );
    totalPoints = _is.ColumnInt(
      'totalPoints',
      this,
    );
    cluesFound = _is.ColumnInt(
      'cluesFound',
      this,
    );
    bestTimeMs = _is.ColumnInt(
      'bestTimeMs',
      this,
    );
    contributions = _is.ColumnInt(
      'contributions',
      this,
    );
  }

  late final ArchivedStatsUpdateTable updateTable;

  late final _is.ColumnInt playerId;

  late final _is.ColumnInt matches;

  late final _is.ColumnInt wins;

  late final _is.ColumnInt totalPoints;

  late final _is.ColumnInt cluesFound;

  late final _is.ColumnInt bestTimeMs;

  late final _is.ColumnInt contributions;

  @override
  List<_is.Column> get columns => [
    id,
    playerId,
    matches,
    wins,
    totalPoints,
    cluesFound,
    bestTimeMs,
    contributions,
  ];
}

class ArchivedStatsInclude extends _is.IncludeObject {
  ArchivedStatsInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ArchivedStats.t;
}

class ArchivedStatsIncludeList extends _is.IncludeList {
  ArchivedStatsIncludeList._({
    _is.WhereExpressionBuilder<ArchivedStatsTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ArchivedStats.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ArchivedStats.t;
}

class ArchivedStatsRepository {
  const ArchivedStatsRepository._();

  /// Returns a list of [ArchivedStats]s matching the given query parameters.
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
  Future<List<ArchivedStats>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArchivedStatsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ArchivedStats>(
      where: where?.call(ArchivedStats.t),
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ArchivedStats]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ArchivedStats.t`.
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
  _ida.Stream<List<ArchivedStats>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArchivedStatsTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ArchivedStats>(
      where: where?.call(ArchivedStats.t),
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ArchivedStats] matching the given query parameters.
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
  Future<ArchivedStats?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArchivedStatsTable>? where,
    int? offset,
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ArchivedStats>(
      where: where?.call(ArchivedStats.t),
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ArchivedStats] by its [id] or null if no such row exists.
  Future<ArchivedStats?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ArchivedStats>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ArchivedStats]s in the list and returns the inserted rows.
  ///
  /// The returned [ArchivedStats]s will have their `id` fields set.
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
  Future<List<ArchivedStats>> insert(
    _is.DatabaseSession session,
    List<ArchivedStats> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ArchivedStats>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ArchivedStats] and returns the inserted row.
  ///
  /// The returned [ArchivedStats] will have its `id` field set.
  Future<ArchivedStats> insertRow(
    _is.DatabaseSession session,
    ArchivedStats row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ArchivedStats>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ArchivedStats]s in the list and returns the resulting rows.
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
  /// The returned [ArchivedStats]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ArchivedStats>> upsert(
    _is.DatabaseSession session,
    List<ArchivedStats> rows, {
    required _is.ColumnSelections<ArchivedStatsTable> conflictColumns,
    _is.ColumnSelections<ArchivedStatsTable>? updateColumns,
    _is.WhereExpressionBuilder<ArchivedStatsTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ArchivedStats>(
      rows,
      conflictColumns: conflictColumns(ArchivedStats.t),
      updateColumns: updateColumns?.call(ArchivedStats.t),
      updateWhere: updateWhere?.call(ArchivedStats.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ArchivedStats] and returns the resulting row.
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
  /// The returned [ArchivedStats] will have its `id` field set.
  Future<ArchivedStats?> upsertRow(
    _is.DatabaseSession session,
    ArchivedStats row, {
    required _is.ColumnSelections<ArchivedStatsTable> conflictColumns,
    _is.ColumnSelections<ArchivedStatsTable>? updateColumns,
    _is.WhereExpressionBuilder<ArchivedStatsTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ArchivedStats>(
      row,
      conflictColumns: conflictColumns(ArchivedStats.t),
      updateColumns: updateColumns?.call(ArchivedStats.t),
      updateWhere: updateWhere?.call(ArchivedStats.t),
      transaction: transaction,
    );
  }

  /// Updates all [ArchivedStats]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ArchivedStats>> update(
    _is.DatabaseSession session,
    List<ArchivedStats> rows, {
    _is.ColumnSelections<ArchivedStatsTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ArchivedStats>(
      rows,
      columns: columns?.call(ArchivedStats.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ArchivedStats]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ArchivedStats> updateRow(
    _is.DatabaseSession session,
    ArchivedStats row, {
    _is.ColumnSelections<ArchivedStatsTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ArchivedStats>(
      row,
      columns: columns?.call(ArchivedStats.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ArchivedStats] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ArchivedStats?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ArchivedStatsUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ArchivedStats>(
      id,
      columnValues: columnValues(ArchivedStats.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ArchivedStats]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ArchivedStats>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ArchivedStatsUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ArchivedStatsTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ArchivedStats>(
      columnValues: columnValues(ArchivedStats.t.updateTable),
      where: where(ArchivedStats.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ArchivedStats]s in the list and returns the deleted rows.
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
  Future<List<ArchivedStats>> delete(
    _is.DatabaseSession session,
    List<ArchivedStats> rows, {
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ArchivedStats>(
      rows,
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ArchivedStats].
  Future<ArchivedStats> deleteRow(
    _is.DatabaseSession session,
    ArchivedStats row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ArchivedStats>(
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
  Future<List<ArchivedStats>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ArchivedStatsTable> where,
    _is.OrderByBuilder<ArchivedStatsTable>? orderBy,
    _is.OrderByListBuilder<ArchivedStatsTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ArchivedStats>(
      where: where(ArchivedStats.t),
      orderBy: orderBy?.call(ArchivedStats.t),
      orderByList: orderByList?.call(ArchivedStats.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ArchivedStatsTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ArchivedStats>(
      where: where?.call(ArchivedStats.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ArchivedStats] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ArchivedStatsTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ArchivedStats>(
      where: where(ArchivedStats.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
