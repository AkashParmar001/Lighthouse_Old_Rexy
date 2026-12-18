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
import 'package:torchtogether_server/src/generated/protocol.dart' as _ibcmqi2y;

abstract class RoundRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  RoundRecord._({
    this.id,
    required this.roomId,
    required this.code,
    required this.accessDigests,
    required this.deadline,
    required this.layout,
    required this.foundIds,
    required this.durationMs,
  });

  factory RoundRecord({
    int? id,
    required int roomId,
    required String code,
    required List<String> accessDigests,
    required DateTime deadline,
    required String layout,
    required List<int> foundIds,
    required int durationMs,
  }) = _RoundRecordImpl;

  factory RoundRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return RoundRecord(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      code: jsonSerialization['code'] as String,
      accessDigests: _ibcmqi2y.Protocol().deserialize<List<String>>(
        jsonSerialization['accessDigests'],
      ),
      deadline: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['deadline'],
      ),
      layout: jsonSerialization['layout'] as String,
      foundIds: _ibcmqi2y.Protocol().deserialize<List<int>>(
        jsonSerialization['foundIds'],
      ),
      durationMs: jsonSerialization['durationMs'] as int,
    );
  }

  static final t = RoundRecordTable();

  static const db = RoundRecordRepository._();

  @override
  int? id;

  int roomId;

  String code;

  List<String> accessDigests;

  DateTime deadline;

  String layout;

  List<int> foundIds;

  int durationMs;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [RoundRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  RoundRecord copyWith({
    int? id,
    int? roomId,
    String? code,
    List<String>? accessDigests,
    DateTime? deadline,
    String? layout,
    List<int>? foundIds,
    int? durationMs,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'RoundRecord',
      if (id != null) 'id': id,
      'roomId': roomId,
      'code': code,
      'accessDigests': accessDigests.toJson(),
      'deadline': deadline.toJson(),
      'layout': layout,
      'foundIds': foundIds.toJson(),
      'durationMs': durationMs,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static RoundRecordInclude include() {
    return RoundRecordInclude._();
  }

  static RoundRecordIncludeList includeList({
    _is.WhereExpressionBuilder<RoundRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    RoundRecordInclude? include,
  }) {
    return RoundRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _RoundRecordImpl extends RoundRecord {
  _RoundRecordImpl({
    int? id,
    required int roomId,
    required String code,
    required List<String> accessDigests,
    required DateTime deadline,
    required String layout,
    required List<int> foundIds,
    required int durationMs,
  }) : super._(
         id: id,
         roomId: roomId,
         code: code,
         accessDigests: accessDigests,
         deadline: deadline,
         layout: layout,
         foundIds: foundIds,
         durationMs: durationMs,
       );

  /// Returns a shallow copy of this [RoundRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  RoundRecord copyWith({
    Object? id = _Undefined,
    int? roomId,
    String? code,
    List<String>? accessDigests,
    DateTime? deadline,
    String? layout,
    List<int>? foundIds,
    int? durationMs,
  }) {
    return RoundRecord(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      code: code ?? this.code,
      accessDigests:
          accessDigests ?? this.accessDigests.map((e0) => e0).toList(),
      deadline: deadline ?? this.deadline,
      layout: layout ?? this.layout,
      foundIds: foundIds ?? this.foundIds.map((e0) => e0).toList(),
      durationMs: durationMs ?? this.durationMs,
    );
  }
}

class RoundRecordUpdateTable extends _is.UpdateTable<RoundRecordTable> {
  RoundRecordUpdateTable(super.table);

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<List<String>, List<String>> accessDigests(
    List<String> value,
  ) => _is.ColumnValue(
    table.accessDigests,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> deadline(DateTime value) =>
      _is.ColumnValue(
        table.deadline,
        value,
      );

  _is.ColumnValue<String, String> layout(String value) => _is.ColumnValue(
    table.layout,
    value,
  );

  _is.ColumnValue<List<int>, List<int>> foundIds(List<int> value) =>
      _is.ColumnValue(
        table.foundIds,
        value,
      );

  _is.ColumnValue<int, int> durationMs(int value) => _is.ColumnValue(
    table.durationMs,
    value,
  );
}

class RoundRecordTable extends _is.Table<int?> {
  RoundRecordTable({super.tableRelation}) : super(tableName: 'torch_round') {
    updateTable = RoundRecordUpdateTable(this);
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    code = _is.ColumnString(
      'code',
      this,
    );
    accessDigests = _is.ColumnSerializable<List<String>>(
      'accessDigests',
      this,
    );
    deadline = _is.ColumnDateTime(
      'deadline',
      this,
    );
    layout = _is.ColumnString(
      'layout',
      this,
    );
    foundIds = _is.ColumnSerializable<List<int>>(
      'foundIds',
      this,
    );
    durationMs = _is.ColumnInt(
      'durationMs',
      this,
    );
  }

  late final RoundRecordUpdateTable updateTable;

  late final _is.ColumnInt roomId;

  late final _is.ColumnString code;

  late final _is.ColumnSerializable<List<String>> accessDigests;

  late final _is.ColumnDateTime deadline;

  late final _is.ColumnString layout;

  late final _is.ColumnSerializable<List<int>> foundIds;

  late final _is.ColumnInt durationMs;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    code,
    accessDigests,
    deadline,
    layout,
    foundIds,
    durationMs,
  ];
}

class RoundRecordInclude extends _is.IncludeObject {
  RoundRecordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => RoundRecord.t;
}

class RoundRecordIncludeList extends _is.IncludeList {
  RoundRecordIncludeList._({
    _is.WhereExpressionBuilder<RoundRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(RoundRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => RoundRecord.t;
}

class RoundRecordRepository {
  const RoundRecordRepository._();

  /// Returns a list of [RoundRecord]s matching the given query parameters.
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
  Future<List<RoundRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoundRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<RoundRecord>(
      where: where?.call(RoundRecord.t),
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [RoundRecord]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `RoundRecord.t`.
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
  _ida.Stream<List<RoundRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoundRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<RoundRecord>(
      where: where?.call(RoundRecord.t),
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [RoundRecord] matching the given query parameters.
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
  Future<RoundRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoundRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<RoundRecord>(
      where: where?.call(RoundRecord.t),
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [RoundRecord] by its [id] or null if no such row exists.
  Future<RoundRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<RoundRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [RoundRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [RoundRecord]s will have their `id` fields set.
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
  Future<List<RoundRecord>> insert(
    _is.DatabaseSession session,
    List<RoundRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<RoundRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [RoundRecord] and returns the inserted row.
  ///
  /// The returned [RoundRecord] will have its `id` field set.
  Future<RoundRecord> insertRow(
    _is.DatabaseSession session,
    RoundRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<RoundRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [RoundRecord]s in the list and returns the resulting rows.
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
  /// The returned [RoundRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoundRecord>> upsert(
    _is.DatabaseSession session,
    List<RoundRecord> rows, {
    required _is.ColumnSelections<RoundRecordTable> conflictColumns,
    _is.ColumnSelections<RoundRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<RoundRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<RoundRecord>(
      rows,
      conflictColumns: conflictColumns(RoundRecord.t),
      updateColumns: updateColumns?.call(RoundRecord.t),
      updateWhere: updateWhere?.call(RoundRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [RoundRecord] and returns the resulting row.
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
  /// The returned [RoundRecord] will have its `id` field set.
  Future<RoundRecord?> upsertRow(
    _is.DatabaseSession session,
    RoundRecord row, {
    required _is.ColumnSelections<RoundRecordTable> conflictColumns,
    _is.ColumnSelections<RoundRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<RoundRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<RoundRecord>(
      row,
      conflictColumns: conflictColumns(RoundRecord.t),
      updateColumns: updateColumns?.call(RoundRecord.t),
      updateWhere: updateWhere?.call(RoundRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [RoundRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoundRecord>> update(
    _is.DatabaseSession session,
    List<RoundRecord> rows, {
    _is.ColumnSelections<RoundRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<RoundRecord>(
      rows,
      columns: columns?.call(RoundRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [RoundRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<RoundRecord> updateRow(
    _is.DatabaseSession session,
    RoundRecord row, {
    _is.ColumnSelections<RoundRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<RoundRecord>(
      row,
      columns: columns?.call(RoundRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [RoundRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<RoundRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<RoundRecordUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<RoundRecord>(
      id,
      columnValues: columnValues(RoundRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [RoundRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<RoundRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<RoundRecordUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<RoundRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<RoundRecord>(
      columnValues: columnValues(RoundRecord.t.updateTable),
      where: where(RoundRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [RoundRecord]s in the list and returns the deleted rows.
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
  Future<List<RoundRecord>> delete(
    _is.DatabaseSession session,
    List<RoundRecord> rows, {
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<RoundRecord>(
      rows,
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [RoundRecord].
  Future<RoundRecord> deleteRow(
    _is.DatabaseSession session,
    RoundRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<RoundRecord>(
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
  Future<List<RoundRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoundRecordTable> where,
    _is.OrderByBuilder<RoundRecordTable>? orderBy,
    _is.OrderByListBuilder<RoundRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<RoundRecord>(
      where: where(RoundRecord.t),
      orderBy: orderBy?.call(RoundRecord.t),
      orderByList: orderByList?.call(RoundRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<RoundRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<RoundRecord>(
      where: where?.call(RoundRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [RoundRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<RoundRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<RoundRecord>(
      where: where(RoundRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
