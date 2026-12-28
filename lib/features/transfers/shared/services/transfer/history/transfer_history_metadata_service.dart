import 'dart:async';
import 'package:zap/shared/models/share_content_kind.dart';

import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';

export 'package:zap/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart';

part 'transfer_history_metadata_models.dart';

class TransferHistoryMetadataService extends AppResource {
  TransferHistoryMetadataService({
    GetStorage? storage,
    EncryptedLocalStorageService? encryptedStorage,
  })  : _storage = storage ?? GetStorage(),
        _encryptedStorageOverride = encryptedStorage;

  static const _entriesKey = 'history.metadata.entries';
  static const _stagedKey = 'history.metadata.staged';

  /// Transfers that may wait for their history entry at once. Well above any
  /// real batch; it stops a peer from growing the saved list without end.
  static const maxStagedTransfers = 1000;

  final GetStorage _storage;
  final EncryptedLocalStorageService? _encryptedStorageOverride;
  EncryptedLocalStorageService get _encryptedStorage =>
      _encryptedStorageOverride ??
      (Zap.maybeFind<EncryptedLocalStorageService>() ??
          Zap.put(EncryptedLocalStorageService(), permanent: true));

  final Map<String, TransferHistoryMetadata> _entryMetadata = {};
  final Map<String, TransferHistoryMetadata> _stagedMetadata = {};

  /// Keys with a write queued that has not started yet.
  final Set<String> _queuedWrites = {};

  @override
  void onInit() {
    super.onInit();
    _hydrate();
  }

  TransferHistoryMetadata? metadataForHistory(String historyId) {
    return _entryMetadata[historyId];
  }

  /// The history id for a received file that its sender calls [transferId].
  ///
  /// Normally the same id. The sender chooses it, though, so when a finished
  /// transfer already uses it the new file gets an id of its own instead of
  /// overwriting that record.
  String historyIdForReceived(String transferId) =>
      _entryMetadata[transferId]?.status == 'completed'
          ? const Uuid().v4()
          : transferId;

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
    _stagedMetadata[key] = metadata.copyWith(
        contentKind: metadata.contentKind == ShareContentKind.file
            ? _stagedMetadata[key]?.contentKind
            : metadata.contentKind);
    while (_stagedMetadata.length > maxStagedTransfers) {
      _stagedMetadata.remove(_stagedMetadata.keys.first);
    }
    _persist(_stagedKey, _stagedMetadata);
  }

  void updateStagedTransfer(
    String transferId, {
    TransferRouteType? routeType,
    bool? encrypted,
    TransferVerificationState? verificationState,
    TransferWorkflowStatus? workflowStatus,
    String? senderLabel,
    String? receiverLabel,
    String? savedPath,
    String? sourcePath,
    DateTime? completedAt,
    String? status,
    String? detail,
  }) {
    final existing = _stagedMetadata[transferId];
    if (existing == null) return;
    _stagedMetadata[transferId] = existing.copyWith(
      routeType: routeType,
      encrypted: encrypted,
      verificationState: verificationState,
      workflowStatus: workflowStatus,
      senderLabel: senderLabel,
      receiverLabel: receiverLabel,
      savedPath: savedPath,
      sourcePath: sourcePath,
      completedAt: completedAt,
      status: status,
      detail: detail,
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
    TransferWorkflowStatus? workflowStatus,
    String? status,
    String? detail,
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
                detail: staged.detail ?? fallback.detail,
              );
    if (base == null) return;
    final metadata = base.copyWith(
      historyId: historyId,
      savedPath: savedPath ?? base.savedPath,
      sourcePath: sourcePath ?? base.sourcePath,
      completedAt: completedAt ?? base.completedAt,
      workflowStatus: workflowStatus,
      status: status ?? base.status,
      detail: detail ?? base.detail,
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
    unawaited(_encryptedStorage.remove(_entriesKey));
    unawaited(_encryptedStorage.remove(_stagedKey));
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
    return _mapFromRaw(raw);
  }

  Map<String, TransferHistoryMetadata> _mapFromRaw(Map<dynamic, dynamic> raw) {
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
    // One waiting write per key is enough: it saves the map as it is when its
    // turn comes. Copying it on every change made a long list quadratic.
    if (!_queuedWrites.add(key)) return;
    _pendingContentWrite = _pendingContentWrite.then((_) async {
      _queuedWrites.remove(key);
      try {
        await _encryptedStorage.writeJson(
          key,
          values.map((entryKey, value) => MapEntry(entryKey, value.toJson())),
        );
      } catch (error) {
        Zap.log('TransferHistoryMetadataService: write failed: $error');
      }
    });
  }

  Future<void> _hydrate() async {
    try {
      final encryptedEntries = await _encryptedStorage.readJson(_entriesKey);
      if (encryptedEntries is Map) {
        _entryMetadata
          ..clear()
          ..addAll(_mapFromRaw(encryptedEntries));
        await _storage.remove(_entriesKey);
      } else {
        _entryMetadata
          ..clear()
          ..addAll(_readMap(_entriesKey));
        if (_entryMetadata.isNotEmpty) {
          await _encryptedStorage.writeJson(
            _entriesKey,
            _entryMetadata.map(
              (entryKey, value) => MapEntry(entryKey, value.toJson()),
            ),
          );
          await _storage.remove(_entriesKey);
        }
      }

      final encryptedStaged = await _encryptedStorage.readJson(_stagedKey);
      if (encryptedStaged is Map) {
        _stagedMetadata
          ..clear()
          ..addAll(_mapFromRaw(encryptedStaged));
        await _storage.remove(_stagedKey);
      } else {
        _stagedMetadata
          ..clear()
          ..addAll(_readMap(_stagedKey));
        if (_stagedMetadata.isNotEmpty) {
          await _encryptedStorage.writeJson(
            _stagedKey,
            _stagedMetadata.map(
              (entryKey, value) => MapEntry(entryKey, value.toJson()),
            ),
          );
          await _storage.remove(_stagedKey);
        }
      }
    } catch (error) {
      Zap.log(
          'TransferHistoryMetadataService: secure hydration failed: $error');
      _entryMetadata
        ..clear()
        ..addAll(_readMap(_entriesKey));
      _stagedMetadata
        ..clear()
        ..addAll(_readMap(_stagedKey));
    }
  }
}
