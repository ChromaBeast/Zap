part of 'transfer_history_metadata_service.dart';

class TransferHistoryMetadata {
  const TransferHistoryMetadata({
    required this.historyId,
    this.transferId,
    this.batchId,
    this.routeType = TransferRouteType.unknown,
    this.encrypted = false,
    this.verificationState = TransferVerificationState.none,
    this.senderLabel,
    this.receiverLabel,
    this.savedPath,
    this.sourcePath,
    this.targetKind = TransferTargetKind.unknown,
    this.targetUid,
    this.targetDeviceId,
    this.sourceDeviceId,
    this.startedAt,
    this.completedAt,
    this.authorizationMode,
    this.status,
    this.detail,
    this.contentKind = ShareContentKind.file,
  });

  final String historyId;
  final String? transferId;
  final String? batchId;
  final TransferRouteType routeType;
  final bool encrypted;
  final TransferVerificationState verificationState;
  final String? senderLabel;
  final String? receiverLabel;
  final String? savedPath;
  final String? sourcePath;
  final TransferTargetKind targetKind;
  final String? targetUid;
  final String? targetDeviceId;
  final String? sourceDeviceId;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? authorizationMode;
  final String? status;
  final String? detail;
  final ShareContentKind contentKind;

  String get routeLabel => routeType.label;

  bool get isVerified => verificationState.isVerified;

  TransferWorkflowStatus? get workflowStatus =>
      TransferWorkflowStatusCodec.fromWireName(status);

  TransferProof get proof => TransferProof(
        routeType: routeType,
        encrypted: encrypted,
        verificationState: verificationState,
        authorizationMode:
            TransferAuthorizationModeValueCodec.fromWireName(authorizationMode),
        senderLabel: senderLabel,
        receiverLabel: receiverLabel,
        savedPath: savedPath,
        sourcePath: sourcePath,
        startedAt: startedAt,
        completedAt: completedAt,
      );

  TransferHistoryMetadata copyWith({
    ShareContentKind? contentKind,
    String? historyId,
    String? transferId,
    String? batchId,
    TransferRouteType? routeType,
    bool? encrypted,
    TransferVerificationState? verificationState,
    String? senderLabel,
    String? receiverLabel,
    String? savedPath,
    String? sourcePath,
    TransferTargetKind? targetKind,
    String? targetUid,
    String? targetDeviceId,
    String? sourceDeviceId,
    DateTime? startedAt,
    DateTime? completedAt,
    String? authorizationMode,
    TransferWorkflowStatus? workflowStatus,
    String? status,
    String? detail,
  }) {
    return TransferHistoryMetadata(
      contentKind: contentKind ?? this.contentKind,
      historyId: historyId ?? this.historyId,
      transferId: transferId ?? this.transferId,
      batchId: batchId ?? this.batchId,
      routeType: routeType ?? this.routeType,
      encrypted: encrypted ?? this.encrypted,
      verificationState: verificationState ?? this.verificationState,
      senderLabel: senderLabel ?? this.senderLabel,
      receiverLabel: receiverLabel ?? this.receiverLabel,
      savedPath: savedPath ?? this.savedPath,
      sourcePath: sourcePath ?? this.sourcePath,
      targetKind: targetKind ?? this.targetKind,
      targetUid: targetUid ?? this.targetUid,
      targetDeviceId: targetDeviceId ?? this.targetDeviceId,
      sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      authorizationMode: authorizationMode ?? this.authorizationMode,
      status: workflowStatus?.wireName ?? status ?? this.status,
      detail: detail ?? this.detail,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (contentKind != ShareContentKind.file) 'contentKind': contentKind.name,
      'historyId': historyId,
      if (transferId != null) 'transferId': transferId,
      if (batchId != null) 'batchId': batchId,
      'routeType': routeType.name,
      'encrypted': encrypted,
      'verificationState': verificationState.name,
      if (senderLabel != null) 'senderLabel': senderLabel,
      if (receiverLabel != null) 'receiverLabel': receiverLabel,
      if (savedPath != null) 'savedPath': savedPath,
      if (sourcePath != null) 'sourcePath': sourcePath,
      'targetKind': targetKind.name,
      if (targetUid != null) 'targetUid': targetUid,
      if (targetDeviceId != null) 'targetDeviceId': targetDeviceId,
      if (sourceDeviceId != null) 'sourceDeviceId': sourceDeviceId,
      if (startedAt != null) 'startedAt': startedAt!.millisecondsSinceEpoch,
      if (completedAt != null)
        'completedAt': completedAt!.millisecondsSinceEpoch,
      if (authorizationMode != null) 'authorizationMode': authorizationMode,
      if (status != null) 'status': status,
      if (detail != null) 'detail': detail,
    };
  }

  factory TransferHistoryMetadata.fromJson(Map<dynamic, dynamic> json) {
    final routeValue =
        json['routeType'] as String? ?? TransferRouteType.unknown.name;
    final verificationValue = json['verificationState'] as String? ??
        TransferVerificationState.none.name;
    final targetKindValue =
        json['targetKind'] as String? ?? TransferTargetKind.unknown.name;
    return TransferHistoryMetadata(
      contentKind: parseShareContentKind(json['contentKind']),
      historyId: json['historyId'] as String? ?? '',
      transferId: json['transferId'] as String?,
      batchId: json['batchId'] as String?,
      routeType: TransferRouteType.values.firstWhereOrNull(
            (value) => value.name == routeValue,
          ) ??
          TransferRouteType.unknown,
      encrypted: json['encrypted'] == true,
      verificationState: TransferVerificationState.values.firstWhereOrNull(
            (value) => value.name == verificationValue,
          ) ??
          TransferVerificationState.none,
      senderLabel: json['senderLabel'] as String?,
      receiverLabel: json['receiverLabel'] as String?,
      savedPath: json['savedPath'] as String?,
      sourcePath: json['sourcePath'] as String?,
      targetKind: TransferTargetKind.values.firstWhereOrNull(
            (value) => value.name == targetKindValue,
          ) ??
          TransferTargetKind.unknown,
      targetUid: json['targetUid'] as String?,
      targetDeviceId: json['targetDeviceId'] as String?,
      sourceDeviceId: json['sourceDeviceId'] as String?,
      startedAt: json['startedAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              (json['startedAt'] as num).toInt(),
            ),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              (json['completedAt'] as num).toInt(),
            ),
      authorizationMode: json['authorizationMode'] as String?,
      status: json['status'] as String?,
      detail: json['detail'] as String?,
    );
  }
}

final Expando<Future<void>> _historyWrites = Expando<Future<void>>();

extension TransferHistoryContent on TransferHistoryMetadataService {
  Future<void> get _pendingContentWrite =>
      _historyWrites[this] ?? Future<void>.value();
  set _pendingContentWrite(Future<void> value) => _historyWrites[this] = value;
  Future<void> flush() => _pendingContentWrite;
  bool sourceReferencedElsewhere(String? source, String excludingId) =>
      source != null &&
      _entryMetadata.entries.any((entry) =>
          entry.key != excludingId && entry.value.sourcePath == source);
  void stageContentKind(String transferId, ShareContentKind kind) {
    if (kind == ShareContentKind.file) return;
    final current = _stagedMetadata[transferId] ??
        TransferHistoryMetadata(historyId: transferId, transferId: transferId);
    stageTransfer(current.copyWith(contentKind: kind));
  }

  /// [stageContentKind] for an incoming file, whose sender chose [transferId].
  void stageReceivedContentKind(String transferId, ShareContentKind kind) {
    if (!_isOwnSend(transferId)) stageContentKind(transferId, kind);
  }

  ShareContentKind contentKindForPath(String path) {
    for (final entry in [..._entryMetadata.values, ..._stagedMetadata.values]) {
      if (entry.savedPath == path || entry.sourcePath == path) {
        return entry.contentKind;
      }
    }
    return ShareContentKind.file;
  }
}
