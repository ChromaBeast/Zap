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

class $SystemNoticesTableTable extends SystemNoticesTable
    with TableInfo<$SystemNoticesTableTable, SystemNoticesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SystemNoticesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _messageMeta =
      const VerificationMeta('message');
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
      'message', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timestampMeta =
      const VerificationMeta('timestamp');
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
      'timestamp', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _isReadMeta = const VerificationMeta('isRead');
  @override
  late final GeneratedColumn<bool> isRead = GeneratedColumn<bool>(
      'is_read', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_read" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _metadataMeta =
      const VerificationMeta('metadata');
  @override
  late final GeneratedColumn<String> metadata = GeneratedColumn<String>(
      'metadata', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, message, timestamp, isRead, type, metadata];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'system_notices_table';
  @override
  VerificationContext validateIntegrity(
      Insertable<SystemNoticesTableData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(_messageMeta,
          message.isAcceptableOrUnknown(data['message']!, _messageMeta));
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(_timestampMeta,
          timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta));
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('is_read')) {
      context.handle(_isReadMeta,
          isRead.isAcceptableOrUnknown(data['is_read']!, _isReadMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('metadata')) {
      context.handle(_metadataMeta,
          metadata.isAcceptableOrUnknown(data['metadata']!, _metadataMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SystemNoticesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SystemNoticesTableData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      message: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}message'])!,
      timestamp: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}timestamp'])!,
      isRead: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_read'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      metadata: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}metadata']),
    );
  }

  @override
  $SystemNoticesTableTable createAlias(String alias) {
    return $SystemNoticesTableTable(attachedDatabase, alias);
  }
}

class SystemNoticesTableData extends DataClass
    implements Insertable<SystemNoticesTableData> {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final bool isRead;
  final String type;
  final String? metadata;
  const SystemNoticesTableData(
      {required this.id,
      required this.title,
      required this.message,
      required this.timestamp,
      required this.isRead,
      required this.type,
      this.metadata});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['is_read'] = Variable<bool>(isRead);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || metadata != null) {
      map['metadata'] = Variable<String>(metadata);
    }
    return map;
  }

  SystemNoticesTableCompanion toCompanion(bool nullToAbsent) {
    return SystemNoticesTableCompanion(
      id: Value(id),
      title: Value(title),
      message: Value(message),
      timestamp: Value(timestamp),
      isRead: Value(isRead),
      type: Value(type),
      metadata: metadata == null && nullToAbsent
          ? const Value.absent()
          : Value(metadata),
    );
  }

  factory SystemNoticesTableData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SystemNoticesTableData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      isRead: serializer.fromJson<bool>(json['isRead']),
      type: serializer.fromJson<String>(json['type']),
      metadata: serializer.fromJson<String?>(json['metadata']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'isRead': serializer.toJson<bool>(isRead),
      'type': serializer.toJson<String>(type),
      'metadata': serializer.toJson<String?>(metadata),
    };
  }

  SystemNoticesTableData copyWith(
          {String? id,
          String? title,
          String? message,
          DateTime? timestamp,
          bool? isRead,
          String? type,
          Value<String?> metadata = const Value.absent()}) =>
      SystemNoticesTableData(
        id: id ?? this.id,
        title: title ?? this.title,
        message: message ?? this.message,
        timestamp: timestamp ?? this.timestamp,
        isRead: isRead ?? this.isRead,
        type: type ?? this.type,
        metadata: metadata.present ? metadata.value : this.metadata,
      );
  SystemNoticesTableData copyWithCompanion(SystemNoticesTableCompanion data) {
    return SystemNoticesTableData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      isRead: data.isRead.present ? data.isRead.value : this.isRead,
      type: data.type.present ? data.type.value : this.type,
      metadata: data.metadata.present ? data.metadata.value : this.metadata,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SystemNoticesTableData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('timestamp: $timestamp, ')
          ..write('isRead: $isRead, ')
          ..write('type: $type, ')
          ..write('metadata: $metadata')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, message, timestamp, isRead, type, metadata);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SystemNoticesTableData &&
          other.id == this.id &&
          other.title == this.title &&
          other.message == this.message &&
          other.timestamp == this.timestamp &&
          other.isRead == this.isRead &&
          other.type == this.type &&
          other.metadata == this.metadata);
}

class SystemNoticesTableCompanion
    extends UpdateCompanion<SystemNoticesTableData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> message;
  final Value<DateTime> timestamp;
  final Value<bool> isRead;
  final Value<String> type;
  final Value<String?> metadata;
  final Value<int> rowid;
  const SystemNoticesTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.isRead = const Value.absent(),
    this.type = const Value.absent(),
    this.metadata = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SystemNoticesTableCompanion.insert({
    required String id,
    required String title,
    required String message,
    required DateTime timestamp,
    this.isRead = const Value.absent(),
    required String type,
    this.metadata = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        message = Value(message),
        timestamp = Value(timestamp),
        type = Value(type);
  static Insertable<SystemNoticesTableData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? message,
    Expression<DateTime>? timestamp,
    Expression<bool>? isRead,
    Expression<String>? type,
    Expression<String>? metadata,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (timestamp != null) 'timestamp': timestamp,
      if (isRead != null) 'is_read': isRead,
      if (type != null) 'type': type,
      if (metadata != null) 'metadata': metadata,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SystemNoticesTableCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? message,
      Value<DateTime>? timestamp,
      Value<bool>? isRead,
      Value<String>? type,
      Value<String?>? metadata,
      Value<int>? rowid}) {
    return SystemNoticesTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      metadata: metadata ?? this.metadata,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (isRead.present) {
      map['is_read'] = Variable<bool>(isRead.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (metadata.present) {
      map['metadata'] = Variable<String>(metadata.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SystemNoticesTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('timestamp: $timestamp, ')
          ..write('isRead: $isRead, ')
          ..write('type: $type, ')
          ..write('metadata: $metadata, ')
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
  late final $SystemNoticesTableTable systemNoticesTable =
      $SystemNoticesTableTable(this);
  late final Index transferHistoryTimestampIdx = Index(
      'transfer_history_timestamp_idx',
      'CREATE INDEX IF NOT EXISTS transfer_history_timestamp_idx ON transfer_history_table (timestamp DESC)');
  late final Index transferHistoryStatusTimestampIdx = Index(
      'transfer_history_status_timestamp_idx',
      'CREATE INDEX IF NOT EXISTS transfer_history_status_timestamp_idx ON transfer_history_table (status, timestamp)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        transferHistoryTable,
        friendsTable,
        systemNoticesTable,
        transferHistoryTimestampIdx,
        transferHistoryStatusTimestampIdx
      ];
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
              .map((e) => (
                    e.readTable<$TransferHistoryTableTable,
                        TransferHistoryTableData>(table),
                    BaseReferences<_$AppDatabase, $TransferHistoryTableTable,
                        TransferHistoryTableData>(db, table, e)
                  ))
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
              .map((e) => (
                    e.readTable<$FriendsTableTable, FriendsTableData>(table),
                    BaseReferences<_$AppDatabase, $FriendsTableTable,
                        FriendsTableData>(db, table, e)
                  ))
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
typedef $$SystemNoticesTableTableCreateCompanionBuilder
    = SystemNoticesTableCompanion Function({
  required String id,
  required String title,
  required String message,
  required DateTime timestamp,
  Value<bool> isRead,
  required String type,
  Value<String?> metadata,
  Value<int> rowid,
});
typedef $$SystemNoticesTableTableUpdateCompanionBuilder
    = SystemNoticesTableCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> message,
  Value<DateTime> timestamp,
  Value<bool> isRead,
  Value<String> type,
  Value<String?> metadata,
  Value<int> rowid,
});

class $$SystemNoticesTableTableFilterComposer
    extends Composer<_$AppDatabase, $SystemNoticesTableTable> {
  $$SystemNoticesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metadata => $composableBuilder(
      column: $table.metadata, builder: (column) => ColumnFilters(column));
}

class $$SystemNoticesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SystemNoticesTableTable> {
  $$SystemNoticesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get message => $composableBuilder(
      column: $table.message, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
      column: $table.timestamp, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRead => $composableBuilder(
      column: $table.isRead, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metadata => $composableBuilder(
      column: $table.metadata, builder: (column) => ColumnOrderings(column));
}

class $$SystemNoticesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SystemNoticesTableTable> {
  $$SystemNoticesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<bool> get isRead =>
      $composableBuilder(column: $table.isRead, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get metadata =>
      $composableBuilder(column: $table.metadata, builder: (column) => column);
}

class $$SystemNoticesTableTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SystemNoticesTableTable,
    SystemNoticesTableData,
    $$SystemNoticesTableTableFilterComposer,
    $$SystemNoticesTableTableOrderingComposer,
    $$SystemNoticesTableTableAnnotationComposer,
    $$SystemNoticesTableTableCreateCompanionBuilder,
    $$SystemNoticesTableTableUpdateCompanionBuilder,
    (
      SystemNoticesTableData,
      BaseReferences<_$AppDatabase, $SystemNoticesTableTable,
          SystemNoticesTableData>
    ),
    SystemNoticesTableData,
    PrefetchHooks Function()> {
  $$SystemNoticesTableTableTableManager(
      _$AppDatabase db, $SystemNoticesTableTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SystemNoticesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SystemNoticesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SystemNoticesTableTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> message = const Value.absent(),
            Value<DateTime> timestamp = const Value.absent(),
            Value<bool> isRead = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String?> metadata = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SystemNoticesTableCompanion(
            id: id,
            title: title,
            message: message,
            timestamp: timestamp,
            isRead: isRead,
            type: type,
            metadata: metadata,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String message,
            required DateTime timestamp,
            Value<bool> isRead = const Value.absent(),
            required String type,
            Value<String?> metadata = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SystemNoticesTableCompanion.insert(
            id: id,
            title: title,
            message: message,
            timestamp: timestamp,
            isRead: isRead,
            type: type,
            metadata: metadata,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SystemNoticesTableTable,
                        SystemNoticesTableData>(table),
                    BaseReferences<_$AppDatabase, $SystemNoticesTableTable,
                        SystemNoticesTableData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SystemNoticesTableTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SystemNoticesTableTable,
    SystemNoticesTableData,
    $$SystemNoticesTableTableFilterComposer,
    $$SystemNoticesTableTableOrderingComposer,
    $$SystemNoticesTableTableAnnotationComposer,
    $$SystemNoticesTableTableCreateCompanionBuilder,
    $$SystemNoticesTableTableUpdateCompanionBuilder,
    (
      SystemNoticesTableData,
      BaseReferences<_$AppDatabase, $SystemNoticesTableTable,
          SystemNoticesTableData>
    ),
    SystemNoticesTableData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TransferHistoryTableTableTableManager get transferHistoryTable =>
      $$TransferHistoryTableTableTableManager(_db, _db.transferHistoryTable);
  $$FriendsTableTableTableManager get friendsTable =>
      $$FriendsTableTableTableManager(_db, _db.friendsTable);
  $$SystemNoticesTableTableTableManager get systemNoticesTable =>
      $$SystemNoticesTableTableTableManager(_db, _db.systemNoticesTable);
}
