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

abstract class ClueDiscovery
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  ClueDiscovery._({
    this.id,
    required this.roundId,
    required this.clue,
    required this.elapsedMs,
  });

  factory ClueDiscovery({
    int? id,
    required int roundId,
    required int clue,
    required int elapsedMs,
  }) = _ClueDiscoveryImpl;

  factory ClueDiscovery.fromJson(Map<String, dynamic> jsonSerialization) {
    return ClueDiscovery(
      id: jsonSerialization['id'] as int?,
      roundId: jsonSerialization['roundId'] as int,
      clue: jsonSerialization['clue'] as int,
      elapsedMs: jsonSerialization['elapsedMs'] as int,
    );
  }

  static final t = ClueDiscoveryTable();

  static const db = ClueDiscoveryRepository._();

  @override
  int? id;

  int roundId;

  int clue;

  int elapsedMs;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [ClueDiscovery]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  ClueDiscovery copyWith({
    int? id,
    int? roundId,
    int? clue,
    int? elapsedMs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ClueDiscovery',
      if (id != null) 'id': id,
      'roundId': roundId,
      'clue': clue,
      'elapsedMs': elapsedMs,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static ClueDiscoveryInclude include() {
    return ClueDiscoveryInclude._();
  }

  static ClueDiscoveryIncludeList includeList({
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    ClueDiscoveryInclude? include,
  }) {
    return ClueDiscoveryIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ClueDiscoveryImpl extends ClueDiscovery {
  _ClueDiscoveryImpl({
    int? id,
    required int roundId,
    required int clue,
    required int elapsedMs,
  }) : super._(
         id: id,
         roundId: roundId,
         clue: clue,
         elapsedMs: elapsedMs,
       );

  /// Returns a shallow copy of this [ClueDiscovery]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  ClueDiscovery copyWith({
    Object? id = _Undefined,
    int? roundId,
    int? clue,
    int? elapsedMs,
  }) {
    return ClueDiscovery(
      id: id is int? ? id : this.id,
      roundId: roundId ?? this.roundId,
      clue: clue ?? this.clue,
      elapsedMs: elapsedMs ?? this.elapsedMs,
    );
  }
}

class ClueDiscoveryUpdateTable extends _is.UpdateTable<ClueDiscoveryTable> {
  ClueDiscoveryUpdateTable(super.table);

  _is.ColumnValue<int, int> roundId(int value) => _is.ColumnValue(
    table.roundId,
    value,
  );

  _is.ColumnValue<int, int> clue(int value) => _is.ColumnValue(
    table.clue,
    value,
  );

  _is.ColumnValue<int, int> elapsedMs(int value) => _is.ColumnValue(
    table.elapsedMs,
    value,
  );
}

class ClueDiscoveryTable extends _is.Table<int?> {
  ClueDiscoveryTable({super.tableRelation})
    : super(tableName: 'torch_clue_discovery') {
    updateTable = ClueDiscoveryUpdateTable(this);
    roundId = _is.ColumnInt(
      'roundId',
      this,
    );
    clue = _is.ColumnInt(
      'clue',
      this,
    );
    elapsedMs = _is.ColumnInt(
      'elapsedMs',
      this,
    );
  }

  late final ClueDiscoveryUpdateTable updateTable;

  late final _is.ColumnInt roundId;

  late final _is.ColumnInt clue;

  late final _is.ColumnInt elapsedMs;

  @override
  List<_is.Column> get columns => [
    id,
    roundId,
    clue,
    elapsedMs,
  ];
}

class ClueDiscoveryInclude extends _is.IncludeObject {
  ClueDiscoveryInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => ClueDiscovery.t;
}

class ClueDiscoveryIncludeList extends _is.IncludeList {
  ClueDiscoveryIncludeList._({
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ClueDiscovery.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => ClueDiscovery.t;
}

class ClueDiscoveryRepository {
  const ClueDiscoveryRepository._();

  /// Returns a list of [ClueDiscovery]s matching the given query parameters.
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
  Future<List<ClueDiscovery>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<ClueDiscovery>(
      where: where?.call(ClueDiscovery.t),
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [ClueDiscovery]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `ClueDiscovery.t`.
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
  _ida.Stream<List<ClueDiscovery>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<ClueDiscovery>(
      where: where?.call(ClueDiscovery.t),
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [ClueDiscovery] matching the given query parameters.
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
  Future<ClueDiscovery?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? where,
    int? offset,
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<ClueDiscovery>(
      where: where?.call(ClueDiscovery.t),
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [ClueDiscovery] by its [id] or null if no such row exists.
  Future<ClueDiscovery?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<ClueDiscovery>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [ClueDiscovery]s in the list and returns the inserted rows.
  ///
  /// The returned [ClueDiscovery]s will have their `id` fields set.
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
  Future<List<ClueDiscovery>> insert(
    _is.DatabaseSession session,
    List<ClueDiscovery> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<ClueDiscovery>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [ClueDiscovery] and returns the inserted row.
  ///
  /// The returned [ClueDiscovery] will have its `id` field set.
  Future<ClueDiscovery> insertRow(
    _is.DatabaseSession session,
    ClueDiscovery row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<ClueDiscovery>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [ClueDiscovery]s in the list and returns the resulting rows.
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
  /// The returned [ClueDiscovery]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ClueDiscovery>> upsert(
    _is.DatabaseSession session,
    List<ClueDiscovery> rows, {
    required _is.ColumnSelections<ClueDiscoveryTable> conflictColumns,
    _is.ColumnSelections<ClueDiscoveryTable>? updateColumns,
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<ClueDiscovery>(
      rows,
      conflictColumns: conflictColumns(ClueDiscovery.t),
      updateColumns: updateColumns?.call(ClueDiscovery.t),
      updateWhere: updateWhere?.call(ClueDiscovery.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [ClueDiscovery] and returns the resulting row.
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
  /// The returned [ClueDiscovery] will have its `id` field set.
  Future<ClueDiscovery?> upsertRow(
    _is.DatabaseSession session,
    ClueDiscovery row, {
    required _is.ColumnSelections<ClueDiscoveryTable> conflictColumns,
    _is.ColumnSelections<ClueDiscoveryTable>? updateColumns,
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<ClueDiscovery>(
      row,
      conflictColumns: conflictColumns(ClueDiscovery.t),
      updateColumns: updateColumns?.call(ClueDiscovery.t),
      updateWhere: updateWhere?.call(ClueDiscovery.t),
      transaction: transaction,
    );
  }

  /// Updates all [ClueDiscovery]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ClueDiscovery>> update(
    _is.DatabaseSession session,
    List<ClueDiscovery> rows, {
    _is.ColumnSelections<ClueDiscoveryTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<ClueDiscovery>(
      rows,
      columns: columns?.call(ClueDiscovery.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [ClueDiscovery]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ClueDiscovery> updateRow(
    _is.DatabaseSession session,
    ClueDiscovery row, {
    _is.ColumnSelections<ClueDiscoveryTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<ClueDiscovery>(
      row,
      columns: columns?.call(ClueDiscovery.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ClueDiscovery] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ClueDiscovery?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<ClueDiscoveryUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<ClueDiscovery>(
      id,
      columnValues: columnValues(ClueDiscovery.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ClueDiscovery]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<ClueDiscovery>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<ClueDiscoveryUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<ClueDiscoveryTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<ClueDiscovery>(
      columnValues: columnValues(ClueDiscovery.t.updateTable),
      where: where(ClueDiscovery.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [ClueDiscovery]s in the list and returns the deleted rows.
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
  Future<List<ClueDiscovery>> delete(
    _is.DatabaseSession session,
    List<ClueDiscovery> rows, {
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<ClueDiscovery>(
      rows,
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [ClueDiscovery].
  Future<ClueDiscovery> deleteRow(
    _is.DatabaseSession session,
    ClueDiscovery row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ClueDiscovery>(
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
  Future<List<ClueDiscovery>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ClueDiscoveryTable> where,
    _is.OrderByBuilder<ClueDiscoveryTable>? orderBy,
    _is.OrderByListBuilder<ClueDiscoveryTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<ClueDiscovery>(
      where: where(ClueDiscovery.t),
      orderBy: orderBy?.call(ClueDiscovery.t),
      orderByList: orderByList?.call(ClueDiscovery.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<ClueDiscoveryTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<ClueDiscovery>(
      where: where?.call(ClueDiscovery.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [ClueDiscovery] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<ClueDiscoveryTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<ClueDiscovery>(
      where: where(ClueDiscovery.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
