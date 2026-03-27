import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/core/services/networking/webrtc/models/webrtc_transfer_models.dart';

enum TransferRouteType {
  direct,
  relay,
  nearby,
  unknown,
}

enum TransferVerificationState {
  none,
  verified,
  failed,
  skipped,
}

enum TransferTargetKind {
  device,
  friend,
  nearby,
  unknown,
}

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

  String get routeLabel {
    switch (routeType) {
      case TransferRouteType.direct:
        return 'Direct';
      case TransferRouteType.relay:
        return 'Relay';
      case TransferRouteType.nearby:
        return 'Nearby';
      case TransferRouteType.unknown:
        return 'Unknown';
    }
  }

  bool get isVerified =>
      verificationState == TransferVerificationState.verified;

  TransferHistoryMetadata copyWith({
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
    String? status,
  }) {
    return TransferHistoryMetadata(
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
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
    );
  }
}

class TransferHistoryMetadataService extends GetxService {
  TransferHistoryMetadataService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _entriesKey = 'history.metadata.entries';
  static const _stagedKey = 'history.metadata.staged';

  final GetStorage _storage;
  final Map<String, TransferHistoryMetadata> _entryMetadata = {};
  final Map<String, TransferHistoryMetadata> _stagedMetadata = {};

  @override
  void onInit() {
    super.onInit();
    _entryMetadata
      ..clear()
      ..addAll(_readMap(_entriesKey));
    _stagedMetadata
      ..clear()
      ..addAll(_readMap(_stagedKey));
  }

  TransferHistoryMetadata? metadataForHistory(String historyId) {
    return _entryMetadata[historyId];
  }

  List<TransferHistoryMetadata> metadataForBatch(String? batchId) {
    if (batchId == null || batchId.isEmpty) return const [];
    final values = _entryMetadata.values
        .where((metadata) => metadata.batchId == batchId)
        .toList(growable: false);
    values.sort((left, right) {
      final leftTime = left.completedAt ?? left.startedAt;
      final rightTime = right.completedAt ?? right.startedAt;
      if (leftTime == null || rightTime == null) return 0;
      return leftTime.compareTo(rightTime);
    });
    return values;
  }

  void stageTransfer(TransferHistoryMetadata metadata) {
    final key = metadata.transferId ?? metadata.historyId;
    if (key.isEmpty) return;
    _stagedMetadata[key] = metadata;
    _persist(_stagedKey, _stagedMetadata);
  }

  void updateStagedTransfer(
    String transferId, {
    TransferRouteType? routeType,
    bool? encrypted,
    TransferVerificationState? verificationState,
    String? senderLabel,
    String? receiverLabel,
    String? savedPath,
    String? sourcePath,
    DateTime? completedAt,
    String? status,
  }) {
    final existing = _stagedMetadata[transferId];
    if (existing == null) return;
    _stagedMetadata[transferId] = existing.copyWith(
      routeType: routeType,
      encrypted: encrypted,
      verificationState: verificationState,
      senderLabel: senderLabel,
      receiverLabel: receiverLabel,
      savedPath: savedPath,
      sourcePath: sourcePath,
      completedAt: completedAt,
      status: status,
    );
    _persist(_stagedKey, _stagedMetadata);
  }

  void attachToHistory(
    String historyId, {
    String? transferId,
    TransferHistoryMetadata? fallback,
    String? savedPath,
    String? sourcePath,
    DateTime? completedAt,
    String? status,
  }) {
    final staged =
        transferId == null ? null : _stagedMetadata.remove(transferId);
    final base = staged == null
        ? fallback
        : fallback == null
            ? staged
            : staged.copyWith(
                routeType: staged.routeType == TransferRouteType.unknown
                    ? fallback.routeType
                    : staged.routeType,
                encrypted: staged.encrypted || fallback.encrypted,
                verificationState:
                    staged.verificationState == TransferVerificationState.none
                        ? fallback.verificationState
                        : staged.verificationState,
                senderLabel: staged.senderLabel ?? fallback.senderLabel,
                receiverLabel: staged.receiverLabel ?? fallback.receiverLabel,
                savedPath: staged.savedPath ?? fallback.savedPath,
                sourcePath: staged.sourcePath ?? fallback.sourcePath,
                targetKind: staged.targetKind == TransferTargetKind.unknown
                    ? fallback.targetKind
                    : staged.targetKind,
                targetUid: staged.targetUid ?? fallback.targetUid,
                targetDeviceId:
                    staged.targetDeviceId ?? fallback.targetDeviceId,
                sourceDeviceId:
                    staged.sourceDeviceId ?? fallback.sourceDeviceId,
                startedAt: staged.startedAt ?? fallback.startedAt,
                completedAt: staged.completedAt ?? fallback.completedAt,
                authorizationMode:
                    staged.authorizationMode ?? fallback.authorizationMode,
                status: staged.status ?? fallback.status,
              );
    if (base == null) return;
    final metadata = base.copyWith(
      historyId: historyId,
      savedPath: savedPath ?? base.savedPath,
      sourcePath: sourcePath ?? base.sourcePath,
      completedAt: completedAt ?? base.completedAt,
      status: status ?? base.status,
    );
    _entryMetadata[historyId] = metadata;
    _persist(_entriesKey, _entryMetadata);
    _persist(_stagedKey, _stagedMetadata);
  }

  void removeHistory(String historyId) {
    _entryMetadata.remove(historyId);
    _persist(_entriesKey, _entryMetadata);
  }

  void clearAll() {
    _entryMetadata.clear();
    _stagedMetadata.clear();
    _storage.remove(_entriesKey);
    _storage.remove(_stagedKey);
  }

  TransferRouteType routeTypeForWebRtc(WebRTCConnectionRoute route) {
    switch (route) {
      case WebRTCConnectionRoute.localNetwork:
      case WebRTCConnectionRoute.directInternet:
        return TransferRouteType.direct;
      case WebRTCConnectionRoute.relayed:
        return TransferRouteType.relay;
      case WebRTCConnectionRoute.unknown:
        return TransferRouteType.unknown;
    }
  }

  Map<String, TransferHistoryMetadata> _readMap(String key) {
    final raw = _storage.read<Map<dynamic, dynamic>>(key) ?? const {};
    final result = <String, TransferHistoryMetadata>{};
    raw.forEach((entryKey, entryValue) {
      if (entryKey is! String || entryValue is! Map) return;
      result[entryKey] = TransferHistoryMetadata.fromJson(entryValue);
    });
    return result;
  }

  void _persist(
    String key,
    Map<String, TransferHistoryMetadata> values,
  ) {
    _storage.write(
      key,
      values.map((entryKey, value) => MapEntry(entryKey, value.toJson())),
    );
  }
}
