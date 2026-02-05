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

class $FriendsTableTable extends FriendsTable
    with TableInfo<$FriendsTableTable, FriendsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FriendsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
      'user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _friendUserIdMeta =
      const VerificationMeta('friendUserId');
  @override
  late final GeneratedColumn<String> friendUserId = GeneratedColumn<String>(
      'friend_user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _friendEmailMeta =
      const VerificationMeta('friendEmail');
  @override
  late final GeneratedColumn<String> friendEmail = GeneratedColumn<String>(
      'friend_email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _friendDisplayNameMeta =
      const VerificationMeta('friendDisplayName');
  @override
  late final GeneratedColumn<String> friendDisplayName =
      GeneratedColumn<String>('friend_display_name', aliasedName, false,
          type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addedAtMeta =
      const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
      'added_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        userId,
        friendUserId,
        friendEmail,
        friendDisplayName,
        addedAt,
        isFavorite
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'friends_table';
  @override
  VerificationContext validateIntegrity(Insertable<FriendsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(_userIdMeta,
          userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta));
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('friend_user_id')) {
      context.handle(
          _friendUserIdMeta,
          friendUserId.isAcceptableOrUnknown(
              data['friend_user_id']!, _friendUserIdMeta));
    } else if (isInserting) {
      context.missing(_friendUserIdMeta);
    }
    if (data.containsKey('friend_email')) {
      context.handle(
          _friendEmailMeta,
          friendEmail.isAcceptableOrUnknown(
              data['friend_email']!, _friendEmailMeta));
    } else if (isInserting) {
      context.missing(_friendEmailMeta);
    }
    if (data.containsKey('friend_display_name')) {
      context.handle(
          _friendDisplayNameMeta,
          friendDisplayName.isAcceptableOrUnknown(
              data['friend_display_name']!, _friendDisplayNameMeta));
    } else if (isInserting) {
      context.missing(_friendDisplayNameMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta,
          addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FriendsTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FriendsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      userId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_id'])!,
      friendUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}friend_user_id'])!,
      friendEmail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}friend_email'])!,
      friendDisplayName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}friend_display_name'])!,
      addedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}added_at'])!,
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
    );
  }

  @override
  $FriendsTableTable createAlias(String alias) {
    return $FriendsTableTable(attachedDatabase, alias);
  }
}

class FriendsTableData extends DataClass
    implements Insertable<FriendsTableData> {
  final String id;
  final String userId;
  final String friendUserId;
  final String friendEmail;
  final String friendDisplayName;
  final DateTime addedAt;
  final bool isFavorite;
  const FriendsTableData(
      {required this.id,
      required this.userId,
      required this.friendUserId,
      required this.friendEmail,
      required this.friendDisplayName,
      required this.addedAt,
      required this.isFavorite});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['friend_user_id'] = Variable<String>(friendUserId);
    map['friend_email'] = Variable<String>(friendEmail);
    map['friend_display_name'] = Variable<String>(friendDisplayName);
    map['added_at'] = Variable<DateTime>(addedAt);
    map['is_favorite'] = Variable<bool>(isFavorite);
    return map;
  }

  FriendsTableCompanion toCompanion(bool nullToAbsent) {
    return FriendsTableCompanion(
      id: Value(id),
      userId: Value(userId),
      friendUserId: Value(friendUserId),
      friendEmail: Value(friendEmail),
      friendDisplayName: Value(friendDisplayName),
      addedAt: Value(addedAt),
      isFavorite: Value(isFavorite),
    );
  }

  factory FriendsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FriendsTableData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      friendUserId: serializer.fromJson<String>(json['friendUserId']),
      friendEmail: serializer.fromJson<String>(json['friendEmail']),
      friendDisplayName: serializer.fromJson<String>(json['friendDisplayName']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'friendUserId': serializer.toJson<String>(friendUserId),
      'friendEmail': serializer.toJson<String>(friendEmail),
      'friendDisplayName': serializer.toJson<String>(friendDisplayName),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'isFavorite': serializer.toJson<bool>(isFavorite),
    };
  }

  FriendsTableData copyWith(
          {String? id,
          String? userId,
          String? friendUserId,
          String? friendEmail,
          String? friendDisplayName,
          DateTime? addedAt,
          bool? isFavorite}) =>
      FriendsTableData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        friendUserId: friendUserId ?? this.friendUserId,
        friendEmail: friendEmail ?? this.friendEmail,
        friendDisplayName: friendDisplayName ?? this.friendDisplayName,
        addedAt: addedAt ?? this.addedAt,
        isFavorite: isFavorite ?? this.isFavorite,
      );
  FriendsTableData copyWithCompanion(FriendsTableCompanion data) {
    return FriendsTableData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      friendUserId: data.friendUserId.present
          ? data.friendUserId.value
          : this.friendUserId,
      friendEmail:
          data.friendEmail.present ? data.friendEmail.value : this.friendEmail,
      friendDisplayName: data.friendDisplayName.present
          ? data.friendDisplayName.value
          : this.friendDisplayName,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FriendsTableData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('friendUserId: $friendUserId, ')
          ..write('friendEmail: $friendEmail, ')
          ..write('friendDisplayName: $friendDisplayName, ')
          ..write('addedAt: $addedAt, ')
          ..write('isFavorite: $isFavorite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, friendUserId, friendEmail,
      friendDisplayName, addedAt, isFavorite);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FriendsTableData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.friendUserId == this.friendUserId &&
          other.friendEmail == this.friendEmail &&
          other.friendDisplayName == this.friendDisplayName &&
          other.addedAt == this.addedAt &&
          other.isFavorite == this.isFavorite);
}

class FriendsTableCompanion extends UpdateCompanion<FriendsTableData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> friendUserId;
  final Value<String> friendEmail;
  final Value<String> friendDisplayName;
  final Value<DateTime> addedAt;
  final Value<bool> isFavorite;
  final Value<int> rowid;
  const FriendsTableCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.friendUserId = const Value.absent(),
    this.friendEmail = const Value.absent(),
    this.friendDisplayName = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FriendsTableCompanion.insert({
    required String id,
    required String userId,
    required String friendUserId,
    required String friendEmail,
    required String friendDisplayName,
    required DateTime addedAt,
    this.isFavorite = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        userId = Value(userId),
        friendUserId = Value(friendUserId),
        friendEmail = Value(friendEmail),
        friendDisplayName = Value(friendDisplayName),
        addedAt = Value(addedAt);
  static Insertable<FriendsTableData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? friendUserId,
    Expression<String>? friendEmail,
    Expression<String>? friendDisplayName,
    Expression<DateTime>? addedAt,
    Expression<bool>? isFavorite,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (friendUserId != null) 'friend_user_id': friendUserId,
      if (friendEmail != null) 'friend_email': friendEmail,
      if (friendDisplayName != null) 'friend_display_name': friendDisplayName,
      if (addedAt != null) 'added_at': addedAt,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FriendsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? userId,
      Value<String>? friendUserId,
      Value<String>? friendEmail,
      Value<String>? friendDisplayName,
      Value<DateTime>? addedAt,
      Value<bool>? isFavorite,
      Value<int>? rowid}) {
    return FriendsTableCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      friendUserId: friendUserId ?? this.friendUserId,
      friendEmail: friendEmail ?? this.friendEmail,
      friendDisplayName: friendDisplayName ?? this.friendDisplayName,
      addedAt: addedAt ?? this.addedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (friendUserId.present) {
      map['friend_user_id'] = Variable<String>(friendUserId.value);
    }
    if (friendEmail.present) {
      map['friend_email'] = Variable<String>(friendEmail.value);
    }
    if (friendDisplayName.present) {
      map['friend_display_name'] = Variable<String>(friendDisplayName.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FriendsTableCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('friendUserId: $friendUserId, ')
          ..write('friendEmail: $friendEmail, ')
          ..write('friendDisplayName: $friendDisplayName, ')
          ..write('addedAt: $addedAt, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FriendRequestsTableTable extends FriendRequestsTable
    with TableInfo<$FriendRequestsTableTable, FriendRequestsTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FriendRequestsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fromUserIdMeta =
      const VerificationMeta('fromUserId');
  @override
  late final GeneratedColumn<String> fromUserId = GeneratedColumn<String>(
      'from_user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fromEmailMeta =
      const VerificationMeta('fromEmail');
  @override
  late final GeneratedColumn<String> fromEmail = GeneratedColumn<String>(
      'from_email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fromDisplayNameMeta =
      const VerificationMeta('fromDisplayName');
  @override
  late final GeneratedColumn<String> fromDisplayName = GeneratedColumn<String>(
      'from_display_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _toUserIdMeta =
      const VerificationMeta('toUserId');
  @override
  late final GeneratedColumn<String> toUserId = GeneratedColumn<String>(
      'to_user_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, fromUserId, fromEmail, fromDisplayName, toUserId, status, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'friend_requests_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<FriendRequestsTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('from_user_id')) {
      context.handle(
          _fromUserIdMeta,
          fromUserId.isAcceptableOrUnknown(
              data['from_user_id']!, _fromUserIdMeta));
    } else if (isInserting) {
      context.missing(_fromUserIdMeta);
    }
    if (data.containsKey('from_email')) {
      context.handle(_fromEmailMeta,
          fromEmail.isAcceptableOrUnknown(data['from_email']!, _fromEmailMeta));
    } else if (isInserting) {
      context.missing(_fromEmailMeta);
    }
    if (data.containsKey('from_display_name')) {
      context.handle(
          _fromDisplayNameMeta,
          fromDisplayName.isAcceptableOrUnknown(
              data['from_display_name']!, _fromDisplayNameMeta));
    } else if (isInserting) {
      context.missing(_fromDisplayNameMeta);
    }
    if (data.containsKey('to_user_id')) {
      context.handle(_toUserIdMeta,
          toUserId.isAcceptableOrUnknown(data['to_user_id']!, _toUserIdMeta));
    } else if (isInserting) {
      context.missing(_toUserIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FriendRequestsTableData map(Map<String, dynamic> data,
      {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FriendRequestsTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      fromUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}from_user_id'])!,
      fromEmail: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}from_email'])!,
      fromDisplayName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}from_display_name'])!,
      toUserId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}to_user_id'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $FriendRequestsTableTable createAlias(String alias) {
    return $FriendRequestsTableTable(attachedDatabase, alias);
  }
}

class FriendRequestsTableData extends DataClass
    implements Insertable<FriendRequestsTableData> {
  final String id;
  final String fromUserId;
  final String fromEmail;
  final String fromDisplayName;
  final String toUserId;
  final String status;
  final DateTime createdAt;
  const FriendRequestsTableData(
      {required this.id,
      required this.fromUserId,
      required this.fromEmail,
      required this.fromDisplayName,
      required this.toUserId,
      required this.status,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['from_user_id'] = Variable<String>(fromUserId);
    map['from_email'] = Variable<String>(fromEmail);
    map['from_display_name'] = Variable<String>(fromDisplayName);
    map['to_user_id'] = Variable<String>(toUserId);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FriendRequestsTableCompanion toCompanion(bool nullToAbsent) {
    return FriendRequestsTableCompanion(
      id: Value(id),
      fromUserId: Value(fromUserId),
      fromEmail: Value(fromEmail),
      fromDisplayName: Value(fromDisplayName),
      toUserId: Value(toUserId),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory FriendRequestsTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FriendRequestsTableData(
      id: serializer.fromJson<String>(json['id']),
      fromUserId: serializer.fromJson<String>(json['fromUserId']),
      fromEmail: serializer.fromJson<String>(json['fromEmail']),
      fromDisplayName: serializer.fromJson<String>(json['fromDisplayName']),
      toUserId: serializer.fromJson<String>(json['toUserId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fromUserId': serializer.toJson<String>(fromUserId),
      'fromEmail': serializer.toJson<String>(fromEmail),
      'fromDisplayName': serializer.toJson<String>(fromDisplayName),
      'toUserId': serializer.toJson<String>(toUserId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FriendRequestsTableData copyWith(
          {String? id,
          String? fromUserId,
          String? fromEmail,
          String? fromDisplayName,
          String? toUserId,
          String? status,
          DateTime? createdAt}) =>
      FriendRequestsTableData(
        id: id ?? this.id,
        fromUserId: fromUserId ?? this.fromUserId,
        fromEmail: fromEmail ?? this.fromEmail,
        fromDisplayName: fromDisplayName ?? this.fromDisplayName,
        toUserId: toUserId ?? this.toUserId,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );
  FriendRequestsTableData copyWithCompanion(FriendRequestsTableCompanion data) {
    return FriendRequestsTableData(
      id: data.id.present ? data.id.value : this.id,
      fromUserId:
          data.fromUserId.present ? data.fromUserId.value : this.fromUserId,
      fromEmail: data.fromEmail.present ? data.fromEmail.value : this.fromEmail,
      fromDisplayName: data.fromDisplayName.present
          ? data.fromDisplayName.value
          : this.fromDisplayName,
      toUserId: data.toUserId.present ? data.toUserId.value : this.toUserId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FriendRequestsTableData(')
          ..write('id: $id, ')
          ..write('fromUserId: $fromUserId, ')
          ..write('fromEmail: $fromEmail, ')
          ..write('fromDisplayName: $fromDisplayName, ')
          ..write('toUserId: $toUserId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, fromUserId, fromEmail, fromDisplayName, toUserId, status, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FriendRequestsTableData &&
          other.id == this.id &&
          other.fromUserId == this.fromUserId &&
          other.fromEmail == this.fromEmail &&
          other.fromDisplayName == this.fromDisplayName &&
          other.toUserId == this.toUserId &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class FriendRequestsTableCompanion
    extends UpdateCompanion<FriendRequestsTableData> {
  final Value<String> id;
  final Value<String> fromUserId;
  final Value<String> fromEmail;
  final Value<String> fromDisplayName;
  final Value<String> toUserId;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FriendRequestsTableCompanion({
    this.id = const Value.absent(),
    this.fromUserId = const Value.absent(),
    this.fromEmail = const Value.absent(),
    this.fromDisplayName = const Value.absent(),
    this.toUserId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FriendRequestsTableCompanion.insert({
    required String id,
    required String fromUserId,
    required String fromEmail,
    required String fromDisplayName,
    required String toUserId,
    required String status,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        fromUserId = Value(fromUserId),
        fromEmail = Value(fromEmail),
        fromDisplayName = Value(fromDisplayName),
        toUserId = Value(toUserId),
        status = Value(status),
        createdAt = Value(createdAt);
  static Insertable<FriendRequestsTableData> custom({
    Expression<String>? id,
    Expression<String>? fromUserId,
    Expression<String>? fromEmail,
    Expression<String>? fromDisplayName,
    Expression<String>? toUserId,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromUserId != null) 'from_user_id': fromUserId,
      if (fromEmail != null) 'from_email': fromEmail,
      if (fromDisplayName != null) 'from_display_name': fromDisplayName,
      if (toUserId != null) 'to_user_id': toUserId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FriendRequestsTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? fromUserId,
      Value<String>? fromEmail,
      Value<String>? fromDisplayName,
      Value<String>? toUserId,
      Value<String>? status,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return FriendRequestsTableCompanion(
      id: id ?? this.id,
      fromUserId: fromUserId ?? this.fromUserId,
      fromEmail: fromEmail ?? this.fromEmail,
      fromDisplayName: fromDisplayName ?? this.fromDisplayName,
      toUserId: toUserId ?? this.toUserId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fromUserId.present) {
      map['from_user_id'] = Variable<String>(fromUserId.value);
    }
    if (fromEmail.present) {
      map['from_email'] = Variable<String>(fromEmail.value);
    }
    if (fromDisplayName.present) {
      map['from_display_name'] = Variable<String>(fromDisplayName.value);
    }
    if (toUserId.present) {
      map['to_user_id'] = Variable<String>(toUserId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FriendRequestsTableCompanion(')
          ..write('id: $id, ')
          ..write('fromUserId: $fromUserId, ')
          ..write('fromEmail: $fromEmail, ')
          ..write('fromDisplayName: $fromDisplayName, ')
          ..write('toUserId: $toUserId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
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
  late final $FriendsTableTable friendsTable = $FriendsTableTable(this);
  late final $FriendRequestsTableTable friendRequestsTable =
      $FriendRequestsTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [transferHistoryTable, friendsTable, friendRequestsTable];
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
typedef $$FriendsTableTableCreateCompanionBuilder = FriendsTableCompanion
    Function({
  required String id,
  required String userId,
  required String friendUserId,
  required String friendEmail,
  required String friendDisplayName,
  required DateTime addedAt,
  Value<bool> isFavorite,
  Value<int> rowid,
});
typedef $$FriendsTableTableUpdateCompanionBuilder = FriendsTableCompanion
    Function({
  Value<String> id,
  Value<String> userId,
  Value<String> friendUserId,
  Value<String> friendEmail,
  Value<String> friendDisplayName,
  Value<DateTime> addedAt,
  Value<bool> isFavorite,
  Value<int> rowid,
});

class $$FriendsTableTableFilterComposer
    extends Composer<_$AppDatabase, $FriendsTableTable> {
  $$FriendsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get friendUserId => $composableBuilder(
      column: $table.friendUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get friendEmail => $composableBuilder(
      column: $table.friendEmail, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get friendDisplayName => $composableBuilder(
      column: $table.friendDisplayName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));
}

class $$FriendsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FriendsTableTable> {
  $$FriendsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userId => $composableBuilder(
      column: $table.userId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get friendUserId => $composableBuilder(
      column: $table.friendUserId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get friendEmail => $composableBuilder(
      column: $table.friendEmail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get friendDisplayName => $composableBuilder(
      column: $table.friendDisplayName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));
}

class $$FriendsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FriendsTableTable> {
  $$FriendsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get friendUserId => $composableBuilder(
      column: $table.friendUserId, builder: (column) => column);

  GeneratedColumn<String> get friendEmail => $composableBuilder(
      column: $table.friendEmail, builder: (column) => column);

  GeneratedColumn<String> get friendDisplayName => $composableBuilder(
      column: $table.friendDisplayName, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);
}

class $$FriendsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FriendsTableTable,
    FriendsTableData,
    $$FriendsTableTableFilterComposer,
    $$FriendsTableTableOrderingComposer,
    $$FriendsTableTableAnnotationComposer,
    $$FriendsTableTableCreateCompanionBuilder,
    $$FriendsTableTableUpdateCompanionBuilder,
    (
      FriendsTableData,
      BaseReferences<_$AppDatabase, $FriendsTableTable, FriendsTableData>
    ),
    FriendsTableData,
    PrefetchHooks Function()> {
  $$FriendsTableTableTableManager(_$AppDatabase db, $FriendsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FriendsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FriendsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FriendsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> userId = const Value.absent(),
            Value<String> friendUserId = const Value.absent(),
            Value<String> friendEmail = const Value.absent(),
            Value<String> friendDisplayName = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FriendsTableCompanion(
            id: id,
            userId: userId,
            friendUserId: friendUserId,
            friendEmail: friendEmail,
            friendDisplayName: friendDisplayName,
            addedAt: addedAt,
            isFavorite: isFavorite,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String userId,
            required String friendUserId,
            required String friendEmail,
            required String friendDisplayName,
            required DateTime addedAt,
            Value<bool> isFavorite = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FriendsTableCompanion.insert(
            id: id,
            userId: userId,
            friendUserId: friendUserId,
            friendEmail: friendEmail,
            friendDisplayName: friendDisplayName,
            addedAt: addedAt,
            isFavorite: isFavorite,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FriendsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FriendsTableTable,
    FriendsTableData,
    $$FriendsTableTableFilterComposer,
    $$FriendsTableTableOrderingComposer,
    $$FriendsTableTableAnnotationComposer,
    $$FriendsTableTableCreateCompanionBuilder,
    $$FriendsTableTableUpdateCompanionBuilder,
    (
      FriendsTableData,
      BaseReferences<_$AppDatabase, $FriendsTableTable, FriendsTableData>
    ),
    FriendsTableData,
    PrefetchHooks Function()>;
typedef $$FriendRequestsTableTableCreateCompanionBuilder
    = FriendRequestsTableCompanion Function({
  required String id,
  required String fromUserId,
  required String fromEmail,
  required String fromDisplayName,
  required String toUserId,
  required String status,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$FriendRequestsTableTableUpdateCompanionBuilder
    = FriendRequestsTableCompanion Function({
  Value<String> id,
  Value<String> fromUserId,
  Value<String> fromEmail,
  Value<String> fromDisplayName,
  Value<String> toUserId,
  Value<String> status,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FriendRequestsTableTableFilterComposer
    extends Composer<_$AppDatabase, $FriendRequestsTableTable> {
  $$FriendRequestsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fromUserId => $composableBuilder(
      column: $table.fromUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fromEmail => $composableBuilder(
      column: $table.fromEmail, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fromDisplayName => $composableBuilder(
      column: $table.fromDisplayName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get toUserId => $composableBuilder(
      column: $table.toUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$FriendRequestsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $FriendRequestsTableTable> {
  $$FriendRequestsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromUserId => $composableBuilder(
      column: $table.fromUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromEmail => $composableBuilder(
      column: $table.fromEmail, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fromDisplayName => $composableBuilder(
      column: $table.fromDisplayName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get toUserId => $composableBuilder(
      column: $table.toUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$FriendRequestsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $FriendRequestsTableTable> {
  $$FriendRequestsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromUserId => $composableBuilder(
      column: $table.fromUserId, builder: (column) => column);

  GeneratedColumn<String> get fromEmail =>
      $composableBuilder(column: $table.fromEmail, builder: (column) => column);

  GeneratedColumn<String> get fromDisplayName => $composableBuilder(
      column: $table.fromDisplayName, builder: (column) => column);

  GeneratedColumn<String> get toUserId =>
      $composableBuilder(column: $table.toUserId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FriendRequestsTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FriendRequestsTableTable,
    FriendRequestsTableData,
    $$FriendRequestsTableTableFilterComposer,
    $$FriendRequestsTableTableOrderingComposer,
    $$FriendRequestsTableTableAnnotationComposer,
    $$FriendRequestsTableTableCreateCompanionBuilder,
    $$FriendRequestsTableTableUpdateCompanionBuilder,
    (
      FriendRequestsTableData,
      BaseReferences<_$AppDatabase, $FriendRequestsTableTable,
          FriendRequestsTableData>
    ),
    FriendRequestsTableData,
    PrefetchHooks Function()> {
  $$FriendRequestsTableTableTableManager(
      _$AppDatabase db, $FriendRequestsTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FriendRequestsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FriendRequestsTableTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FriendRequestsTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> fromUserId = const Value.absent(),
            Value<String> fromEmail = const Value.absent(),
            Value<String> fromDisplayName = const Value.absent(),
            Value<String> toUserId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FriendRequestsTableCompanion(
            id: id,
            fromUserId: fromUserId,
            fromEmail: fromEmail,
            fromDisplayName: fromDisplayName,
            toUserId: toUserId,
            status: status,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String fromUserId,
            required String fromEmail,
            required String fromDisplayName,
            required String toUserId,
            required String status,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              FriendRequestsTableCompanion.insert(
            id: id,
            fromUserId: fromUserId,
            fromEmail: fromEmail,
            fromDisplayName: fromDisplayName,
            toUserId: toUserId,
            status: status,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FriendRequestsTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FriendRequestsTableTable,
    FriendRequestsTableData,
    $$FriendRequestsTableTableFilterComposer,
    $$FriendRequestsTableTableOrderingComposer,
    $$FriendRequestsTableTableAnnotationComposer,
    $$FriendRequestsTableTableCreateCompanionBuilder,
    $$FriendRequestsTableTableUpdateCompanionBuilder,
    (
      FriendRequestsTableData,
      BaseReferences<_$AppDatabase, $FriendRequestsTableTable,
          FriendRequestsTableData>
    ),
    FriendRequestsTableData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransferHistoryTableTableTableManager get transferHistoryTable =>
      $$TransferHistoryTableTableTableManager(_db, _db.transferHistoryTable);
  $$FriendsTableTableTableManager get friendsTable =>
      $$FriendsTableTableTableManager(_db, _db.friendsTable);
  $$FriendRequestsTableTableTableManager get friendRequestsTable =>
      $$FriendRequestsTableTableTableManager(_db, _db.friendRequestsTable);
}
