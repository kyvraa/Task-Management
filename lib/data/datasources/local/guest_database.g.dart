// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guest_database.dart';

// ignore_for_file: type=lint
class $GuestTasksTable extends GuestTasks
    with TableInfo<$GuestTasksTable, GuestTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuestTasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trashedMeta =
      const VerificationMeta('trashed');
  @override
  late final GeneratedColumn<bool> trashed = GeneratedColumn<bool>(
      'trashed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("trashed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _completeMeta =
      const VerificationMeta('complete');
  @override
  late final GeneratedColumn<bool> complete = GeneratedColumn<bool>(
      'complete', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("complete" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _deadlineMsMeta =
      const VerificationMeta('deadlineMs');
  @override
  late final GeneratedColumn<int> deadlineMs = GeneratedColumn<int>(
      'deadline_ms', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _revisionMeta =
      const VerificationMeta('revision');
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
      'revision', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _updatedAtMsMeta =
      const VerificationMeta('updatedAtMs');
  @override
  late final GeneratedColumn<int> updatedAtMs = GeneratedColumn<int>(
      'updated_at_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, payload, trashed, complete, deadlineMs, revision, updatedAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guest_tasks';
  @override
  VerificationContext validateIntegrity(Insertable<GuestTask> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('trashed')) {
      context.handle(_trashedMeta,
          trashed.isAcceptableOrUnknown(data['trashed']!, _trashedMeta));
    }
    if (data.containsKey('complete')) {
      context.handle(_completeMeta,
          complete.isAcceptableOrUnknown(data['complete']!, _completeMeta));
    }
    if (data.containsKey('deadline_ms')) {
      context.handle(
          _deadlineMsMeta,
          deadlineMs.isAcceptableOrUnknown(
              data['deadline_ms']!, _deadlineMsMeta));
    }
    if (data.containsKey('revision')) {
      context.handle(_revisionMeta,
          revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta));
    }
    if (data.containsKey('updated_at_ms')) {
      context.handle(
          _updatedAtMsMeta,
          updatedAtMs.isAcceptableOrUnknown(
              data['updated_at_ms']!, _updatedAtMsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GuestTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuestTask(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      trashed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}trashed'])!,
      complete: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}complete'])!,
      deadlineMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}deadline_ms']),
      revision: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}revision'])!,
      updatedAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at_ms'])!,
    );
  }

  @override
  $GuestTasksTable createAlias(String alias) {
    return $GuestTasksTable(attachedDatabase, alias);
  }
}

class GuestTask extends DataClass implements Insertable<GuestTask> {
  /// Stable guest task identity, also used as the import receipt key.
  final String id;

  /// Full serialized task document.
  final String payload;

  /// Whether the task is in trash and hidden from active lists.
  final bool trashed;

  /// Whether the task is completed.
  final bool complete;

  /// Deadline as epoch milliseconds, when the document carries one.
  final int? deadlineMs;

  /// Optimistic-concurrency revision from task metadata.
  final int revision;

  /// Last local write as epoch milliseconds.
  final int updatedAtMs;
  const GuestTask(
      {required this.id,
      required this.payload,
      required this.trashed,
      required this.complete,
      this.deadlineMs,
      required this.revision,
      required this.updatedAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    map['trashed'] = Variable<bool>(trashed);
    map['complete'] = Variable<bool>(complete);
    if (!nullToAbsent || deadlineMs != null) {
      map['deadline_ms'] = Variable<int>(deadlineMs);
    }
    map['revision'] = Variable<int>(revision);
    map['updated_at_ms'] = Variable<int>(updatedAtMs);
    return map;
  }

  GuestTasksCompanion toCompanion(bool nullToAbsent) {
    return GuestTasksCompanion(
      id: Value(id),
      payload: Value(payload),
      trashed: Value(trashed),
      complete: Value(complete),
      deadlineMs: deadlineMs == null && nullToAbsent
          ? const Value.absent()
          : Value(deadlineMs),
      revision: Value(revision),
      updatedAtMs: Value(updatedAtMs),
    );
  }

  factory GuestTask.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuestTask(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
      trashed: serializer.fromJson<bool>(json['trashed']),
      complete: serializer.fromJson<bool>(json['complete']),
      deadlineMs: serializer.fromJson<int?>(json['deadlineMs']),
      revision: serializer.fromJson<int>(json['revision']),
      updatedAtMs: serializer.fromJson<int>(json['updatedAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
      'trashed': serializer.toJson<bool>(trashed),
      'complete': serializer.toJson<bool>(complete),
      'deadlineMs': serializer.toJson<int?>(deadlineMs),
      'revision': serializer.toJson<int>(revision),
      'updatedAtMs': serializer.toJson<int>(updatedAtMs),
    };
  }

  GuestTask copyWith(
          {String? id,
          String? payload,
          bool? trashed,
          bool? complete,
          Value<int?> deadlineMs = const Value.absent(),
          int? revision,
          int? updatedAtMs}) =>
      GuestTask(
        id: id ?? this.id,
        payload: payload ?? this.payload,
        trashed: trashed ?? this.trashed,
        complete: complete ?? this.complete,
        deadlineMs: deadlineMs.present ? deadlineMs.value : this.deadlineMs,
        revision: revision ?? this.revision,
        updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      );
  GuestTask copyWithCompanion(GuestTasksCompanion data) {
    return GuestTask(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
      trashed: data.trashed.present ? data.trashed.value : this.trashed,
      complete: data.complete.present ? data.complete.value : this.complete,
      deadlineMs:
          data.deadlineMs.present ? data.deadlineMs.value : this.deadlineMs,
      revision: data.revision.present ? data.revision.value : this.revision,
      updatedAtMs:
          data.updatedAtMs.present ? data.updatedAtMs.value : this.updatedAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuestTask(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('trashed: $trashed, ')
          ..write('complete: $complete, ')
          ..write('deadlineMs: $deadlineMs, ')
          ..write('revision: $revision, ')
          ..write('updatedAtMs: $updatedAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, payload, trashed, complete, deadlineMs, revision, updatedAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuestTask &&
          other.id == this.id &&
          other.payload == this.payload &&
          other.trashed == this.trashed &&
          other.complete == this.complete &&
          other.deadlineMs == this.deadlineMs &&
          other.revision == this.revision &&
          other.updatedAtMs == this.updatedAtMs);
}

class GuestTasksCompanion extends UpdateCompanion<GuestTask> {
  final Value<String> id;
  final Value<String> payload;
  final Value<bool> trashed;
  final Value<bool> complete;
  final Value<int?> deadlineMs;
  final Value<int> revision;
  final Value<int> updatedAtMs;
  final Value<int> rowid;
  const GuestTasksCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.trashed = const Value.absent(),
    this.complete = const Value.absent(),
    this.deadlineMs = const Value.absent(),
    this.revision = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuestTasksCompanion.insert({
    required String id,
    required String payload,
    this.trashed = const Value.absent(),
    this.complete = const Value.absent(),
    this.deadlineMs = const Value.absent(),
    this.revision = const Value.absent(),
    this.updatedAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        payload = Value(payload);
  static Insertable<GuestTask> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<bool>? trashed,
    Expression<bool>? complete,
    Expression<int>? deadlineMs,
    Expression<int>? revision,
    Expression<int>? updatedAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (trashed != null) 'trashed': trashed,
      if (complete != null) 'complete': complete,
      if (deadlineMs != null) 'deadline_ms': deadlineMs,
      if (revision != null) 'revision': revision,
      if (updatedAtMs != null) 'updated_at_ms': updatedAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuestTasksCompanion copyWith(
      {Value<String>? id,
      Value<String>? payload,
      Value<bool>? trashed,
      Value<bool>? complete,
      Value<int?>? deadlineMs,
      Value<int>? revision,
      Value<int>? updatedAtMs,
      Value<int>? rowid}) {
    return GuestTasksCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      trashed: trashed ?? this.trashed,
      complete: complete ?? this.complete,
      deadlineMs: deadlineMs ?? this.deadlineMs,
      revision: revision ?? this.revision,
      updatedAtMs: updatedAtMs ?? this.updatedAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (trashed.present) {
      map['trashed'] = Variable<bool>(trashed.value);
    }
    if (complete.present) {
      map['complete'] = Variable<bool>(complete.value);
    }
    if (deadlineMs.present) {
      map['deadline_ms'] = Variable<int>(deadlineMs.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (updatedAtMs.present) {
      map['updated_at_ms'] = Variable<int>(updatedAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuestTasksCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('trashed: $trashed, ')
          ..write('complete: $complete, ')
          ..write('deadlineMs: $deadlineMs, ')
          ..write('revision: $revision, ')
          ..write('updatedAtMs: $updatedAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GuestActivityTable extends GuestActivity
    with TableInfo<$GuestActivityTable, GuestActivityData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GuestActivityTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateMsMeta = const VerificationMeta('dateMs');
  @override
  late final GeneratedColumn<int> dateMs = GeneratedColumn<int>(
      'date_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, type, dateMs, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'guest_activity';
  @override
  VerificationContext validateIntegrity(Insertable<GuestActivityData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('date_ms')) {
      context.handle(_dateMsMeta,
          dateMs.isAcceptableOrUnknown(data['date_ms']!, _dateMsMeta));
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GuestActivityData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GuestActivityData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      dateMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}date_ms'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
    );
  }

  @override
  $GuestActivityTable createAlias(String alias) {
    return $GuestActivityTable(attachedDatabase, alias);
  }
}

class GuestActivityData extends DataClass
    implements Insertable<GuestActivityData> {
  /// Stable activity identity (project or template identity).
  final String id;

  /// Activity discriminator, for example `personalProject`.
  final String type;

  /// Activity date as epoch milliseconds.
  final int dateMs;

  /// Full serialized activity document.
  final String payload;
  const GuestActivityData(
      {required this.id,
      required this.type,
      required this.dateMs,
      required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['date_ms'] = Variable<int>(dateMs);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  GuestActivityCompanion toCompanion(bool nullToAbsent) {
    return GuestActivityCompanion(
      id: Value(id),
      type: Value(type),
      dateMs: Value(dateMs),
      payload: Value(payload),
    );
  }

  factory GuestActivityData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GuestActivityData(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      dateMs: serializer.fromJson<int>(json['dateMs']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'dateMs': serializer.toJson<int>(dateMs),
      'payload': serializer.toJson<String>(payload),
    };
  }

  GuestActivityData copyWith(
          {String? id, String? type, int? dateMs, String? payload}) =>
      GuestActivityData(
        id: id ?? this.id,
        type: type ?? this.type,
        dateMs: dateMs ?? this.dateMs,
        payload: payload ?? this.payload,
      );
  GuestActivityData copyWithCompanion(GuestActivityCompanion data) {
    return GuestActivityData(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      dateMs: data.dateMs.present ? data.dateMs.value : this.dateMs,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GuestActivityData(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('dateMs: $dateMs, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, dateMs, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GuestActivityData &&
          other.id == this.id &&
          other.type == this.type &&
          other.dateMs == this.dateMs &&
          other.payload == this.payload);
}

class GuestActivityCompanion extends UpdateCompanion<GuestActivityData> {
  final Value<String> id;
  final Value<String> type;
  final Value<int> dateMs;
  final Value<String> payload;
  final Value<int> rowid;
  const GuestActivityCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.dateMs = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GuestActivityCompanion.insert({
    required String id,
    required String type,
    this.dateMs = const Value.absent(),
    required String payload,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        type = Value(type),
        payload = Value(payload);
  static Insertable<GuestActivityData> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<int>? dateMs,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (dateMs != null) 'date_ms': dateMs,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GuestActivityCompanion copyWith(
      {Value<String>? id,
      Value<String>? type,
      Value<int>? dateMs,
      Value<String>? payload,
      Value<int>? rowid}) {
    return GuestActivityCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      dateMs: dateMs ?? this.dateMs,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (dateMs.present) {
      map['date_ms'] = Variable<int>(dateMs.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GuestActivityCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('dateMs: $dateMs, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CacheEntriesTable extends CacheEntries
    with TableInfo<$CacheEntriesTable, CacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta =
      const VerificationMeta('cacheKey');
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
      'cache_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadMeta =
      const VerificationMeta('payload');
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
      'payload', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMsMeta =
      const VerificationMeta('createdAtMs');
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
      'created_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMsMeta =
      const VerificationMeta('expiresAtMs');
  @override
  late final GeneratedColumn<int> expiresAtMs = GeneratedColumn<int>(
      'expires_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [cacheKey, payload, createdAtMs, expiresAtMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cache_entries';
  @override
  VerificationContext validateIntegrity(Insertable<CacheEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(_cacheKeyMeta,
          cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta));
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(_payloadMeta,
          payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta));
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
          _createdAtMsMeta,
          createdAtMs.isAcceptableOrUnknown(
              data['created_at_ms']!, _createdAtMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('expires_at_ms')) {
      context.handle(
          _expiresAtMsMeta,
          expiresAtMs.isAcceptableOrUnknown(
              data['expires_at_ms']!, _expiresAtMsMeta));
    } else if (isInserting) {
      context.missing(_expiresAtMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  CacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CacheEntry(
      cacheKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cache_key'])!,
      payload: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!,
      createdAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at_ms'])!,
      expiresAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}expires_at_ms'])!,
    );
  }

  @override
  $CacheEntriesTable createAlias(String alias) {
    return $CacheEntriesTable(attachedDatabase, alias);
  }
}

class CacheEntry extends DataClass implements Insertable<CacheEntry> {
  /// Namespaced cache key, for example `analytics:v1:...`.
  final String cacheKey;

  /// Serialized derived value.
  final String payload;

  /// Creation instant as epoch milliseconds.
  final int createdAtMs;

  /// Expiry instant as epoch milliseconds; reads after this miss.
  final int expiresAtMs;
  const CacheEntry(
      {required this.cacheKey,
      required this.payload,
      required this.createdAtMs,
      required this.expiresAtMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['payload'] = Variable<String>(payload);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['expires_at_ms'] = Variable<int>(expiresAtMs);
    return map;
  }

  CacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return CacheEntriesCompanion(
      cacheKey: Value(cacheKey),
      payload: Value(payload),
      createdAtMs: Value(createdAtMs),
      expiresAtMs: Value(expiresAtMs),
    );
  }

  factory CacheEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CacheEntry(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      expiresAtMs: serializer.fromJson<int>(json['expiresAtMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'payload': serializer.toJson<String>(payload),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'expiresAtMs': serializer.toJson<int>(expiresAtMs),
    };
  }

  CacheEntry copyWith(
          {String? cacheKey,
          String? payload,
          int? createdAtMs,
          int? expiresAtMs}) =>
      CacheEntry(
        cacheKey: cacheKey ?? this.cacheKey,
        payload: payload ?? this.payload,
        createdAtMs: createdAtMs ?? this.createdAtMs,
        expiresAtMs: expiresAtMs ?? this.expiresAtMs,
      );
  CacheEntry copyWithCompanion(CacheEntriesCompanion data) {
    return CacheEntry(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAtMs:
          data.createdAtMs.present ? data.createdAtMs.value : this.createdAtMs,
      expiresAtMs:
          data.expiresAtMs.present ? data.expiresAtMs.value : this.expiresAtMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntry(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('expiresAtMs: $expiresAtMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cacheKey, payload, createdAtMs, expiresAtMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CacheEntry &&
          other.cacheKey == this.cacheKey &&
          other.payload == this.payload &&
          other.createdAtMs == this.createdAtMs &&
          other.expiresAtMs == this.expiresAtMs);
}

class CacheEntriesCompanion extends UpdateCompanion<CacheEntry> {
  final Value<String> cacheKey;
  final Value<String> payload;
  final Value<int> createdAtMs;
  final Value<int> expiresAtMs;
  final Value<int> rowid;
  const CacheEntriesCompanion({
    this.cacheKey = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.expiresAtMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CacheEntriesCompanion.insert({
    required String cacheKey,
    required String payload,
    required int createdAtMs,
    required int expiresAtMs,
    this.rowid = const Value.absent(),
  })  : cacheKey = Value(cacheKey),
        payload = Value(payload),
        createdAtMs = Value(createdAtMs),
        expiresAtMs = Value(expiresAtMs);
  static Insertable<CacheEntry> custom({
    Expression<String>? cacheKey,
    Expression<String>? payload,
    Expression<int>? createdAtMs,
    Expression<int>? expiresAtMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (payload != null) 'payload': payload,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (expiresAtMs != null) 'expires_at_ms': expiresAtMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CacheEntriesCompanion copyWith(
      {Value<String>? cacheKey,
      Value<String>? payload,
      Value<int>? createdAtMs,
      Value<int>? expiresAtMs,
      Value<int>? rowid}) {
    return CacheEntriesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      payload: payload ?? this.payload,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      expiresAtMs: expiresAtMs ?? this.expiresAtMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (expiresAtMs.present) {
      map['expires_at_ms'] = Variable<int>(expiresAtMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CacheEntriesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('payload: $payload, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('expiresAtMs: $expiresAtMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$GuestDatabase extends GeneratedDatabase {
  _$GuestDatabase(QueryExecutor e) : super(e);
  $GuestDatabaseManager get managers => $GuestDatabaseManager(this);
  late final $GuestTasksTable guestTasks = $GuestTasksTable(this);
  late final $GuestActivityTable guestActivity = $GuestActivityTable(this);
  late final $CacheEntriesTable cacheEntries = $CacheEntriesTable(this);
  late final Index guestTasksVisibleDeadline = Index(
      'guest_tasks_visible_deadline',
      'CREATE INDEX guest_tasks_visible_deadline ON guest_tasks (trashed, deadline_ms)');
  late final Index guestTasksCompleteDeadline = Index(
      'guest_tasks_complete_deadline',
      'CREATE INDEX guest_tasks_complete_deadline ON guest_tasks (complete, deadline_ms)');
  late final Index guestActivityTypeDate = Index('guest_activity_type_date',
      'CREATE INDEX guest_activity_type_date ON guest_activity (type, date_ms)');
  late final Index cacheEntriesExpiry = Index('cache_entries_expiry',
      'CREATE INDEX cache_entries_expiry ON cache_entries (expires_at_ms)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        guestTasks,
        guestActivity,
        cacheEntries,
        guestTasksVisibleDeadline,
        guestTasksCompleteDeadline,
        guestActivityTypeDate,
        cacheEntriesExpiry
      ];
}

typedef $$GuestTasksTableCreateCompanionBuilder = GuestTasksCompanion Function({
  required String id,
  required String payload,
  Value<bool> trashed,
  Value<bool> complete,
  Value<int?> deadlineMs,
  Value<int> revision,
  Value<int> updatedAtMs,
  Value<int> rowid,
});
typedef $$GuestTasksTableUpdateCompanionBuilder = GuestTasksCompanion Function({
  Value<String> id,
  Value<String> payload,
  Value<bool> trashed,
  Value<bool> complete,
  Value<int?> deadlineMs,
  Value<int> revision,
  Value<int> updatedAtMs,
  Value<int> rowid,
});

class $$GuestTasksTableFilterComposer
    extends Composer<_$GuestDatabase, $GuestTasksTable> {
  $$GuestTasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get trashed => $composableBuilder(
      column: $table.trashed, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get complete => $composableBuilder(
      column: $table.complete, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get deadlineMs => $composableBuilder(
      column: $table.deadlineMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get revision => $composableBuilder(
      column: $table.revision, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnFilters(column));
}

class $$GuestTasksTableOrderingComposer
    extends Composer<_$GuestDatabase, $GuestTasksTable> {
  $$GuestTasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get trashed => $composableBuilder(
      column: $table.trashed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get complete => $composableBuilder(
      column: $table.complete, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get deadlineMs => $composableBuilder(
      column: $table.deadlineMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get revision => $composableBuilder(
      column: $table.revision, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => ColumnOrderings(column));
}

class $$GuestTasksTableAnnotationComposer
    extends Composer<_$GuestDatabase, $GuestTasksTable> {
  $$GuestTasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<bool> get trashed =>
      $composableBuilder(column: $table.trashed, builder: (column) => column);

  GeneratedColumn<bool> get complete =>
      $composableBuilder(column: $table.complete, builder: (column) => column);

  GeneratedColumn<int> get deadlineMs => $composableBuilder(
      column: $table.deadlineMs, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get updatedAtMs => $composableBuilder(
      column: $table.updatedAtMs, builder: (column) => column);
}

class $$GuestTasksTableTableManager extends RootTableManager<
    _$GuestDatabase,
    $GuestTasksTable,
    GuestTask,
    $$GuestTasksTableFilterComposer,
    $$GuestTasksTableOrderingComposer,
    $$GuestTasksTableAnnotationComposer,
    $$GuestTasksTableCreateCompanionBuilder,
    $$GuestTasksTableUpdateCompanionBuilder,
    (GuestTask, BaseReferences<_$GuestDatabase, $GuestTasksTable, GuestTask>),
    GuestTask,
    PrefetchHooks Function()> {
  $$GuestTasksTableTableManager(_$GuestDatabase db, $GuestTasksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuestTasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuestTasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuestTasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<bool> trashed = const Value.absent(),
            Value<bool> complete = const Value.absent(),
            Value<int?> deadlineMs = const Value.absent(),
            Value<int> revision = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GuestTasksCompanion(
            id: id,
            payload: payload,
            trashed: trashed,
            complete: complete,
            deadlineMs: deadlineMs,
            revision: revision,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String payload,
            Value<bool> trashed = const Value.absent(),
            Value<bool> complete = const Value.absent(),
            Value<int?> deadlineMs = const Value.absent(),
            Value<int> revision = const Value.absent(),
            Value<int> updatedAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GuestTasksCompanion.insert(
            id: id,
            payload: payload,
            trashed: trashed,
            complete: complete,
            deadlineMs: deadlineMs,
            revision: revision,
            updatedAtMs: updatedAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GuestTasksTableProcessedTableManager = ProcessedTableManager<
    _$GuestDatabase,
    $GuestTasksTable,
    GuestTask,
    $$GuestTasksTableFilterComposer,
    $$GuestTasksTableOrderingComposer,
    $$GuestTasksTableAnnotationComposer,
    $$GuestTasksTableCreateCompanionBuilder,
    $$GuestTasksTableUpdateCompanionBuilder,
    (GuestTask, BaseReferences<_$GuestDatabase, $GuestTasksTable, GuestTask>),
    GuestTask,
    PrefetchHooks Function()>;
typedef $$GuestActivityTableCreateCompanionBuilder = GuestActivityCompanion
    Function({
  required String id,
  required String type,
  Value<int> dateMs,
  required String payload,
  Value<int> rowid,
});
typedef $$GuestActivityTableUpdateCompanionBuilder = GuestActivityCompanion
    Function({
  Value<String> id,
  Value<String> type,
  Value<int> dateMs,
  Value<String> payload,
  Value<int> rowid,
});

class $$GuestActivityTableFilterComposer
    extends Composer<_$GuestDatabase, $GuestActivityTable> {
  $$GuestActivityTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dateMs => $composableBuilder(
      column: $table.dateMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));
}

class $$GuestActivityTableOrderingComposer
    extends Composer<_$GuestDatabase, $GuestActivityTable> {
  $$GuestActivityTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dateMs => $composableBuilder(
      column: $table.dateMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));
}

class $$GuestActivityTableAnnotationComposer
    extends Composer<_$GuestDatabase, $GuestActivityTable> {
  $$GuestActivityTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get dateMs =>
      $composableBuilder(column: $table.dateMs, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$GuestActivityTableTableManager extends RootTableManager<
    _$GuestDatabase,
    $GuestActivityTable,
    GuestActivityData,
    $$GuestActivityTableFilterComposer,
    $$GuestActivityTableOrderingComposer,
    $$GuestActivityTableAnnotationComposer,
    $$GuestActivityTableCreateCompanionBuilder,
    $$GuestActivityTableUpdateCompanionBuilder,
    (
      GuestActivityData,
      BaseReferences<_$GuestDatabase, $GuestActivityTable, GuestActivityData>
    ),
    GuestActivityData,
    PrefetchHooks Function()> {
  $$GuestActivityTableTableManager(
      _$GuestDatabase db, $GuestActivityTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GuestActivityTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GuestActivityTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GuestActivityTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<int> dateMs = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              GuestActivityCompanion(
            id: id,
            type: type,
            dateMs: dateMs,
            payload: payload,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String type,
            Value<int> dateMs = const Value.absent(),
            required String payload,
            Value<int> rowid = const Value.absent(),
          }) =>
              GuestActivityCompanion.insert(
            id: id,
            type: type,
            dateMs: dateMs,
            payload: payload,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$GuestActivityTableProcessedTableManager = ProcessedTableManager<
    _$GuestDatabase,
    $GuestActivityTable,
    GuestActivityData,
    $$GuestActivityTableFilterComposer,
    $$GuestActivityTableOrderingComposer,
    $$GuestActivityTableAnnotationComposer,
    $$GuestActivityTableCreateCompanionBuilder,
    $$GuestActivityTableUpdateCompanionBuilder,
    (
      GuestActivityData,
      BaseReferences<_$GuestDatabase, $GuestActivityTable, GuestActivityData>
    ),
    GuestActivityData,
    PrefetchHooks Function()>;
typedef $$CacheEntriesTableCreateCompanionBuilder = CacheEntriesCompanion
    Function({
  required String cacheKey,
  required String payload,
  required int createdAtMs,
  required int expiresAtMs,
  Value<int> rowid,
});
typedef $$CacheEntriesTableUpdateCompanionBuilder = CacheEntriesCompanion
    Function({
  Value<String> cacheKey,
  Value<String> payload,
  Value<int> createdAtMs,
  Value<int> expiresAtMs,
  Value<int> rowid,
});

class $$CacheEntriesTableFilterComposer
    extends Composer<_$GuestDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
      column: $table.cacheKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expiresAtMs => $composableBuilder(
      column: $table.expiresAtMs, builder: (column) => ColumnFilters(column));
}

class $$CacheEntriesTableOrderingComposer
    extends Composer<_$GuestDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
      column: $table.cacheKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expiresAtMs => $composableBuilder(
      column: $table.expiresAtMs, builder: (column) => ColumnOrderings(column));
}

class $$CacheEntriesTableAnnotationComposer
    extends Composer<_$GuestDatabase, $CacheEntriesTable> {
  $$CacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => column);

  GeneratedColumn<int> get expiresAtMs => $composableBuilder(
      column: $table.expiresAtMs, builder: (column) => column);
}

class $$CacheEntriesTableTableManager extends RootTableManager<
    _$GuestDatabase,
    $CacheEntriesTable,
    CacheEntry,
    $$CacheEntriesTableFilterComposer,
    $$CacheEntriesTableOrderingComposer,
    $$CacheEntriesTableAnnotationComposer,
    $$CacheEntriesTableCreateCompanionBuilder,
    $$CacheEntriesTableUpdateCompanionBuilder,
    (
      CacheEntry,
      BaseReferences<_$GuestDatabase, $CacheEntriesTable, CacheEntry>
    ),
    CacheEntry,
    PrefetchHooks Function()> {
  $$CacheEntriesTableTableManager(_$GuestDatabase db, $CacheEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CacheEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CacheEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> cacheKey = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> createdAtMs = const Value.absent(),
            Value<int> expiresAtMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheEntriesCompanion(
            cacheKey: cacheKey,
            payload: payload,
            createdAtMs: createdAtMs,
            expiresAtMs: expiresAtMs,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String cacheKey,
            required String payload,
            required int createdAtMs,
            required int expiresAtMs,
            Value<int> rowid = const Value.absent(),
          }) =>
              CacheEntriesCompanion.insert(
            cacheKey: cacheKey,
            payload: payload,
            createdAtMs: createdAtMs,
            expiresAtMs: expiresAtMs,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CacheEntriesTableProcessedTableManager = ProcessedTableManager<
    _$GuestDatabase,
    $CacheEntriesTable,
    CacheEntry,
    $$CacheEntriesTableFilterComposer,
    $$CacheEntriesTableOrderingComposer,
    $$CacheEntriesTableAnnotationComposer,
    $$CacheEntriesTableCreateCompanionBuilder,
    $$CacheEntriesTableUpdateCompanionBuilder,
    (
      CacheEntry,
      BaseReferences<_$GuestDatabase, $CacheEntriesTable, CacheEntry>
    ),
    CacheEntry,
    PrefetchHooks Function()>;

class $GuestDatabaseManager {
  final _$GuestDatabase _db;
  $GuestDatabaseManager(this._db);
  $$GuestTasksTableTableManager get guestTasks =>
      $$GuestTasksTableTableManager(_db, _db.guestTasks);
  $$GuestActivityTableTableManager get guestActivity =>
      $$GuestActivityTableTableManager(_db, _db.guestActivity);
  $$CacheEntriesTableTableManager get cacheEntries =>
      $$CacheEntriesTableTableManager(_db, _db.cacheEntries);
}
