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

abstract class SavedRoom
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SavedRoom._({
    this.id,
    required this.code,
    required this.hostDigest,
    required this.members,
    required this.started,
    required this.expiresAt,
  });

  factory SavedRoom({
    int? id,
    required String code,
    required String hostDigest,
    required String members,
    required bool started,
    required DateTime expiresAt,
  }) = _SavedRoomImpl;

  factory SavedRoom.fromJson(Map<String, dynamic> jsonSerialization) {
    return SavedRoom(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      hostDigest: jsonSerialization['hostDigest'] as String,
      members: jsonSerialization['members'] as String,
      started: _is.BoolJsonExtension.fromJson(jsonSerialization['started']),
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
    );
  }

  static final t = SavedRoomTable();

  static const db = SavedRoomRepository._();

  @override
  int? id;

  String code;

  String hostDigest;

  String members;

  bool started;

  DateTime expiresAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SavedRoom]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SavedRoom copyWith({
    int? id,
    String? code,
    String? hostDigest,
    String? members,
    bool? started,
    DateTime? expiresAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SavedRoom',
      if (id != null) 'id': id,
      'code': code,
      'hostDigest': hostDigest,
      'members': members,
      'started': started,
      'expiresAt': expiresAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static SavedRoomInclude include() {
    return SavedRoomInclude._();
  }

  static SavedRoomIncludeList includeList({
    _is.WhereExpressionBuilder<SavedRoomTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    SavedRoomInclude? include,
  }) {
    return SavedRoomIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SavedRoomImpl extends SavedRoom {
  _SavedRoomImpl({
    int? id,
    required String code,
    required String hostDigest,
    required String members,
    required bool started,
    required DateTime expiresAt,
  }) : super._(
         id: id,
         code: code,
         hostDigest: hostDigest,
         members: members,
         started: started,
         expiresAt: expiresAt,
       );

  /// Returns a shallow copy of this [SavedRoom]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SavedRoom copyWith({
    Object? id = _Undefined,
    String? code,
    String? hostDigest,
    String? members,
    bool? started,
    DateTime? expiresAt,
  }) {
    return SavedRoom(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      hostDigest: hostDigest ?? this.hostDigest,
      members: members ?? this.members,
      started: started ?? this.started,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}

class SavedRoomUpdateTable extends _is.UpdateTable<SavedRoomTable> {
  SavedRoomUpdateTable(super.table);

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<String, String> hostDigest(String value) => _is.ColumnValue(
    table.hostDigest,
    value,
  );

  _is.ColumnValue<String, String> members(String value) => _is.ColumnValue(
    table.members,
    value,
  );

  _is.ColumnValue<bool, bool> started(bool value) => _is.ColumnValue(
    table.started,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );
}

class SavedRoomTable extends _is.Table<int?> {
  SavedRoomTable({super.tableRelation}) : super(tableName: 'torch_room') {
    updateTable = SavedRoomUpdateTable(this);
    code = _is.ColumnString(
      'code',
      this,
    );
    hostDigest = _is.ColumnString(
      'hostDigest',
      this,
    );
    members = _is.ColumnString(
      'members',
      this,
    );
    started = _is.ColumnBool(
      'started',
      this,
    );
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
  }

  late final SavedRoomUpdateTable updateTable;

  late final _is.ColumnString code;

  late final _is.ColumnString hostDigest;

  late final _is.ColumnString members;

  late final _is.ColumnBool started;

  late final _is.ColumnDateTime expiresAt;

  @override
  List<_is.Column> get columns => [
    id,
    code,
    hostDigest,
    members,
    started,
    expiresAt,
  ];
}

class SavedRoomInclude extends _is.IncludeObject {
  SavedRoomInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => SavedRoom.t;
}

class SavedRoomIncludeList extends _is.IncludeList {
  SavedRoomIncludeList._({
    _is.WhereExpressionBuilder<SavedRoomTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SavedRoom.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SavedRoom.t;
}

class SavedRoomRepository {
  const SavedRoomRepository._();

  /// Returns a list of [SavedRoom]s matching the given query parameters.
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
  Future<List<SavedRoom>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SavedRoomTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SavedRoom>(
      where: where?.call(SavedRoom.t),
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SavedRoom]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SavedRoom.t`.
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
  _ida.Stream<List<SavedRoom>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SavedRoomTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SavedRoom>(
      where: where?.call(SavedRoom.t),
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SavedRoom] matching the given query parameters.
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
  Future<SavedRoom?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SavedRoomTable>? where,
    int? offset,
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SavedRoom>(
      where: where?.call(SavedRoom.t),
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SavedRoom] by its [id] or null if no such row exists.
  Future<SavedRoom?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SavedRoom>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SavedRoom]s in the list and returns the inserted rows.
  ///
  /// The returned [SavedRoom]s will have their `id` fields set.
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
  Future<List<SavedRoom>> insert(
    _is.DatabaseSession session,
    List<SavedRoom> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SavedRoom>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SavedRoom] and returns the inserted row.
  ///
  /// The returned [SavedRoom] will have its `id` field set.
  Future<SavedRoom> insertRow(
    _is.DatabaseSession session,
    SavedRoom row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SavedRoom>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SavedRoom]s in the list and returns the resulting rows.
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
  /// The returned [SavedRoom]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SavedRoom>> upsert(
    _is.DatabaseSession session,
    List<SavedRoom> rows, {
    required _is.ColumnSelections<SavedRoomTable> conflictColumns,
    _is.ColumnSelections<SavedRoomTable>? updateColumns,
    _is.WhereExpressionBuilder<SavedRoomTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SavedRoom>(
      rows,
      conflictColumns: conflictColumns(SavedRoom.t),
      updateColumns: updateColumns?.call(SavedRoom.t),
      updateWhere: updateWhere?.call(SavedRoom.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SavedRoom] and returns the resulting row.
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
  /// The returned [SavedRoom] will have its `id` field set.
  Future<SavedRoom?> upsertRow(
    _is.DatabaseSession session,
    SavedRoom row, {
    required _is.ColumnSelections<SavedRoomTable> conflictColumns,
    _is.ColumnSelections<SavedRoomTable>? updateColumns,
    _is.WhereExpressionBuilder<SavedRoomTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SavedRoom>(
      row,
      conflictColumns: conflictColumns(SavedRoom.t),
      updateColumns: updateColumns?.call(SavedRoom.t),
      updateWhere: updateWhere?.call(SavedRoom.t),
      transaction: transaction,
    );
  }

  /// Updates all [SavedRoom]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SavedRoom>> update(
    _is.DatabaseSession session,
    List<SavedRoom> rows, {
    _is.ColumnSelections<SavedRoomTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SavedRoom>(
      rows,
      columns: columns?.call(SavedRoom.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SavedRoom]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SavedRoom> updateRow(
    _is.DatabaseSession session,
    SavedRoom row, {
    _is.ColumnSelections<SavedRoomTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SavedRoom>(
      row,
      columns: columns?.call(SavedRoom.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SavedRoom] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SavedRoom?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SavedRoomUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SavedRoom>(
      id,
      columnValues: columnValues(SavedRoom.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SavedRoom]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SavedRoom>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SavedRoomUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SavedRoomTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SavedRoom>(
      columnValues: columnValues(SavedRoom.t.updateTable),
      where: where(SavedRoom.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SavedRoom]s in the list and returns the deleted rows.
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
  Future<List<SavedRoom>> delete(
    _is.DatabaseSession session,
    List<SavedRoom> rows, {
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SavedRoom>(
      rows,
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SavedRoom].
  Future<SavedRoom> deleteRow(
    _is.DatabaseSession session,
    SavedRoom row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SavedRoom>(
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
  Future<List<SavedRoom>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SavedRoomTable> where,
    _is.OrderByBuilder<SavedRoomTable>? orderBy,
    _is.OrderByListBuilder<SavedRoomTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SavedRoom>(
      where: where(SavedRoom.t),
      orderBy: orderBy?.call(SavedRoom.t),
      orderByList: orderByList?.call(SavedRoom.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SavedRoomTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SavedRoom>(
      where: where?.call(SavedRoom.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SavedRoom] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SavedRoomTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SavedRoom>(
      where: where(SavedRoom.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
