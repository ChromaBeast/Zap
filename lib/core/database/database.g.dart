// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TransferHistoryTableTable extends TransferHistoryTable
    with TableInfo<$TransferHistoryTableTable, TransferHistoryTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransferHistoryTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fileNameMeta =
      const VerificationMeta('fileName');
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
      'file_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fileSizeMeta =
      const VerificationMeta('fileSize');
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
      'file_size', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _userOrDeviceNameMeta =
      const VerificationMeta('userOrDeviceName');
  @override
  late final GeneratedColumn<String> userOrDeviceName = GeneratedColumn<String>(
      'user_or_device_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isSenderMeta =
      const VerificationMeta('isSender');
  @override
  late final GeneratedColumn<bool> isSender = GeneratedColumn<bool>(
      'is_sender', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_sender" IN (0, 1))'));
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        fileName,
        fileSize,
        userOrDeviceName,
        isSender,
        timestamp,
        status,
        filePath
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transfer_history_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<TransferHistoryTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(_fileNameMeta,
          fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta));
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(_fileSizeMeta,
          fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta));
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('user_or_device_name')) {
      context.handle(
          _userOrDeviceNameMeta,
          userOrDeviceName.isAcceptableOrUnknown(
              data['user_or_device_name']!, _userOrDeviceNameMeta));
    } else if (isInserting) {
      context.missing(_userOrDeviceNameMeta);
    }
    if (data.containsKey('is_sender')) {
      context.handle(_isSenderMeta,
          isSender.isAcceptableOrUnknown(data['is_sender']!, _isSenderMeta));
    } else if (isInserting) {
      context.missing(_isSenderMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransferHistoryTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransferHistoryTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      fileName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_name'])!,
      fileSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_size'])!,
      userOrDeviceName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}user_or_device_name'])!,
      isSender: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_sender'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path']),
    );
  }

  @override
  $TransferHistoryTableTable createAlias(String alias) {
    return $TransferHistoryTableTable(attachedDatabase, alias);
  }
}

class TransferHistoryTableData extends DataClass
    implements Insertable<TransferHistoryTableData> {
  final String id;
  final String fileName;
  final int fileSize;
  final String userOrDeviceName;
  final bool isSender;
  final DateTime timestamp;
  final String status;
  final String? filePath;
  const TransferHistoryTableData(
      {required this.id,
      required this.fileName,
      required this.fileSize,
      required this.userOrDeviceName,
      required this.isSender,
      required this.timestamp,
      required this.status,
      this.filePath});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_name'] = Variable<String>(fileName);
    map['file_size'] = Variable<int>(fileSize);
    map['user_or_device_name'] = Variable<String>(userOrDeviceName);
    map['is_sender'] = Variable<bool>(isSender);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    return map;
  }

  TransferHistoryTableCompanion toCompanion(bool nullToAbsent) {
    return TransferHistoryTableCompanion(
      id: Value(id),
      fileName: Value(fileName),
      fileSize: Value(fileSize),
      userOrDeviceName: Value(userOrDeviceName),
      isSender: Value(isSender),
      timestamp: Value(timestamp),
      status: Value(status),
      filePath: filePath == null && nullToAbsent
          ? const Value.absent()
          : Value(filePath),
    );
  }

  factory TransferHistoryTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransferHistoryTableData(
      id: serializer.fromJson<String>(json['id']),
      fileName: serializer.fromJson<String>(json['fileName']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      userOrDeviceName: serializer.fromJson<String>(json['userOrDeviceName']),
      isSender: serializer.fromJson<bool>(json['isSender']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      status: serializer.fromJson<String>(json['status']),
      filePath: serializer.fromJson<String?>(json['filePath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fileName': serializer.toJson<String>(fileName),
      'fileSize': serializer.toJson<int>(fileSize),
      'userOrDeviceName': serializer.toJson<String>(userOrDeviceName),
      'isSender': serializer.toJson<bool>(isSender),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'status': serializer.toJson<String>(status),
      'filePath': serializer.toJson<String?>(filePath),
    };
  }

  TransferHistoryTableData copyWith(
          {String? id,
          String? fileName,
          int? fileSize,
          String? userOrDeviceName,
          bool? isSender,
          DateTime? timestamp,
          String? status,
          Value<String?> filePath = const Value.absent()}) =>
      TransferHistoryTableData(
        id: id ?? this.id,
        fileName: fileName ?? this.fileName,
        fileSize: fileSize ?? this.fileSize,
        userOrDeviceName: userOrDeviceName ?? this.userOrDeviceName,
        isSender: isSender ?? this.isSender,
        timestamp: timestamp ?? this.timestamp,
        status: status ?? this.status,
        filePath: filePath.present ? filePath.value : this.filePath,
      );
  TransferHistoryTableData copyWithCompanion(
      TransferHistoryTableCompanion data) {
    return TransferHistoryTableData(
      id: data.id.present ? data.id.value : this.id,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      userOrDeviceName: data.userOrDeviceName.present
          ? data.userOrDeviceName.value
          : this.userOrDeviceName,
      isSender: data.isSender.present ? data.isSender.value : this.isSender,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      status: data.status.present ? data.status.value : this.status,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransferHistoryTableData(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('fileSize: $fileSize, ')
          ..write('userOrDeviceName: $userOrDeviceName, ')
          ..write('isSender: $isSender, ')
          ..write('timestamp: $timestamp, ')
          ..write('status: $status, ')
          ..write('filePath: $filePath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fileName, fileSize, userOrDeviceName,
      isSender, timestamp, status, filePath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransferHistoryTableData &&
          other.id == this.id &&
          other.fileName == this.fileName &&
          other.fileSize == this.fileSize &&
          other.userOrDeviceName == this.userOrDeviceName &&
          other.isSender == this.isSender &&
          other.timestamp == this.timestamp &&
          other.status == this.status &&
          other.filePath == this.filePath);
}

class TransferHistoryTableCompanion
    extends UpdateCompanion<TransferHistoryTableData> {
  final Value<String> id;
  final Value<String> fileName;
  final Value<int> fileSize;
  final Value<String> userOrDeviceName;
  final Value<bool> isSender;
  final Value<DateTime> timestamp;
  final Value<String> status;
  final Value<String?> filePath;
  final Value<int> rowid;
  const TransferHistoryTableCompanion({
    this.id = const Value.absent(),
    this.fileName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.userOrDeviceName = const Value.absent(),
    this.isSender = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.status = const Value.absent(),
    this.filePath = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransferHistoryTableCompanion.insert({
    required String id,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required DateTime timestamp,
    required String status,
    this.filePath = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        fileName = Value(fileName),
        fileSize = Value(fileSize),
        userOrDeviceName = Value(userOrDeviceName),
        isSender = Value(isSender),
        timestamp = Value(timestamp),
        status = Value(status);
  static Insertable<TransferHistoryTableData> custom({
    Expression<String>? id,
    Expression<String>? fileName,
    Expression<int>? fileSize,
    Expression<String>? userOrDeviceName,
    Expression<bool>? isSender,
    Expression<DateTime>? timestamp,
    Expression<String>? status,
    Expression<String>? filePath,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fileName != null) 'file_name': fileName,
      if (fileSize != null) 'file_size': fileSize,
      if (userOrDeviceName != null) 'user_or_device_name': userOrDeviceName,
      if (isSender != null) 'is_sender': isSender,
      if (timestamp != null) 'timestamp': timestamp,
      if (status != null) 'status': status,
      if (filePath != null) 'file_path': filePath,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransferHistoryTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? fileName,
      Value<int>? fileSize,
      Value<String>? userOrDeviceName,
      Value<bool>? isSender,
      Value<DateTime>? timestamp,
      Value<String>? status,
      Value<String?>? filePath,
      Value<int>? rowid}) {
    return TransferHistoryTableCompanion(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      userOrDeviceName: userOrDeviceName ?? this.userOrDeviceName,
      isSender: isSender ?? this.isSender,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      filePath: filePath ?? this.filePath,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (userOrDeviceName.present) {
      map['user_or_device_name'] = Variable<String>(userOrDeviceName.value);
    }
    if (isSender.present) {
      map['is_sender'] = Variable<bool>(isSender.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransferHistoryTableCompanion(')
          ..write('id: $id, ')
          ..write('fileName: $fileName, ')
          ..write('fileSize: $fileSize, ')
          ..write('userOrDeviceName: $userOrDeviceName, ')
          ..write('isSender: $isSender, ')
          ..write('timestamp: $timestamp, ')
          ..write('status: $status, ')
          ..write('filePath: $filePath, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TransferHistoryTableTable transferHistoryTable =
      $TransferHistoryTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [transferHistoryTable];
}

typedef $$TransferHistoryTableTableCreateCompanionBuilder
    = TransferHistoryTableCompanion Function({
  required String id,
  required String fileName,
  required int fileSize,
  required String userOrDeviceName,
  required bool isSender,
  required DateTime timestamp,
  required String status,
  Value<String?> filePath,
  Value<int> rowid,
});
typedef $$TransferHistoryTableTableUpdateCompanionBuilder
    = TransferHistoryTableCompanion Function({
  Value<String> id,
  Value<String> fileName,
  Value<int> fileSize,
  Value<String> userOrDeviceName,
  Value<bool> isSender,
  Value<DateTime> timestamp,
  Value<String> status,
  Value<String?> filePath,
  Value<int> rowid,
});

class $$TransferHistoryTableTableFilterComposer
    extends Composer<_$AppDatabase, $TransferHistoryTableTable> {
  $$TransferHistoryTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileName => $composableBuilder(
      column: $table.fileName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userOrDeviceName => $composableBuilder(
      column: $table.userOrDeviceName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isSender => $composableBuilder(
      column: $table.isSender, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));
}

class $$TransferHistoryTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TransferHistoryTableTable> {
  $$TransferHistoryTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileName => $composableBuilder(
      column: $table.fileName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userOrDeviceName => $composableBuilder(
      column: $table.userOrDeviceName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isSender => $composableBuilder(
      column: $table.isSender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));
}

class $$TransferHistoryTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransferHistoryTableTable> {
  $$TransferHistoryTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get userOrDeviceName => $composableBuilder(
      column: $table.userOrDeviceName, builder: (column) => column);

  GeneratedColumn<bool> get isSender =>
      $composableBuilder(column: $table.isSender, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);
}

class $$TransferHistoryTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransferHistoryTableTable,
    TransferHistoryTableData,
    $$TransferHistoryTableTableFilterComposer,
    $$TransferHistoryTableTableOrderingComposer,
    $$TransferHistoryTableTableAnnotationComposer,
    $$TransferHistoryTableTableCreateCompanionBuilder,
    $$TransferHistoryTableTableUpdateCompanionBuilder,
    (
      TransferHistoryTableData,
      BaseReferences<_$AppDatabase, $TransferHistoryTableTable,
          TransferHistoryTableData>
    ),
    TransferHistoryTableData,
    PrefetchHooks Function()> {
  $$TransferHistoryTableTableTableManager(
      _$AppDatabase db, $TransferHistoryTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransferHistoryTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransferHistoryTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransferHistoryTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> fileName = const Value.absent(),
            Value<int> fileSize = const Value.absent(),
            Value<String> userOrDeviceName = const Value.absent(),
            Value<bool> isSender = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> filePath = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransferHistoryTableCompanion(
            id: id,
            fileName: fileName,
            fileSize: fileSize,
            userOrDeviceName: userOrDeviceName,
            isSender: isSender,
            timestamp: timestamp,
            status: status,
            filePath: filePath,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String fileName,
            required int fileSize,
            required String userOrDeviceName,
            required bool isSender,
            required DateTime timestamp,
            required String status,
            Value<String?> filePath = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransferHistoryTableCompanion.insert(
            id: id,
            fileName: fileName,
            fileSize: fileSize,
            userOrDeviceName: userOrDeviceName,
            isSender: isSender,
            timestamp: timestamp,
            status: status,
            filePath: filePath,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransferHistoryTableTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $TransferHistoryTableTable,
        TransferHistoryTableData,
        $$TransferHistoryTableTableFilterComposer,
        $$TransferHistoryTableTableOrderingComposer,
        $$TransferHistoryTableTableAnnotationComposer,
        $$TransferHistoryTableTableCreateCompanionBuilder,
        $$TransferHistoryTableTableUpdateCompanionBuilder,
        (
          TransferHistoryTableData,
          BaseReferences<_$AppDatabase, $TransferHistoryTableTable,
              TransferHistoryTableData>
        ),
        TransferHistoryTableData,
        PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransferHistoryTableTableTableManager get transferHistoryTable =>
      $$TransferHistoryTableTableTableManager(_db, _db.transferHistoryTable);
}
