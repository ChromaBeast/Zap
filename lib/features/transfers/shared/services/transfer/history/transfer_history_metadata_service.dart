import 'dart:async';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/models/transfer_outcome.dart';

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

  /// Sends of this run that are not staged in full, by [markOwnSend].
  final Set<String> _ownSends = {};

  /// Ids handed to received files whose entry is not attached yet.
  final Set<String> _idsBeingReceived = {};

  /// Keys with a write queued that has not started yet.
  final Set<String> _queuedWrites = {};

  /// The saved entries are being read. Until that ends, [_hydration] is what
  /// to wait for, and what was removed meanwhile must not come back with them.
  bool _hydrating = false;
  Future<void> _hydration = Future<void>.value();
  final Set<String> _removedWhileHydrating = {};
  bool _clearedWhileHydrating = false;

  @override
  void onInit() {
    super.onInit();
    _hydration = _hydrate();
  }

  TransferHistoryMetadata? metadataForHistory(String historyId) {
    return _entryMetadata[historyId];
  }

  /// The history id for a received file that its sender calls [transferId].
  ///
  /// Normally the same id. The sender chooses it, though, so when a finished
  /// transfer or one of this device's own sends already uses it, the new file
  /// gets an id of its own instead of overwriting that record. The id is then
  /// held until [attachToHistory], so files arriving together never share it.
  Future<String> historyIdForReceived(String transferId) async {
    if (_hydrating) await _hydration;
    final earlier = _entryMetadata[transferId];
    final taken = _isOwnSend(transferId) ||
        earlier?.sourcePath != null ||
        (parseTransferOutcome(earlier?.status)?.isSuccess ?? false);
    // Adding it fails when another file that is being saved holds it.
    if (taken || !_idsBeingReceived.add(transferId)) return const Uuid().v4();
    return transferId;
  }

  /// Remembers that this device sends under [transferId], for transports that
  /// stage nothing (or only the content kind) for a send.
  void markOwnSend(String transferId) {
    if (!_ownSends.add(transferId)) return;
    if (_ownSends.length > maxStagedTransfers) _ownSends.remove(_ownSends.first);
  }

  /// Whether [transferId] is a send of this device.
  bool _isOwnSend(String transferId) {
    if (_ownSends.contains(transferId)) return true;
    final staged = _stagedMetadata[transferId];
    return staged != null &&
        (staged.sourcePath != null ||
            staged.targetKind != TransferTargetKind.unknown);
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

  /// Saves the metadata staged for [transferId], completed from [fallback],
  /// under [historyId]. Pass [received] for an incoming file: its sender chose
  /// the id, so it must not take what is staged for a send of this device.
  void attachToHistory(
    String historyId, {
    String? transferId,
    bool received = false,
    TransferHistoryMetadata? fallback,
    String? savedPath,
    String? sourcePath,
    DateTime? completedAt,
    TransferWorkflowStatus? workflowStatus,
    String? status,
    String? detail,
  }) {
    if (received) _idsBeingReceived.remove(historyId);
    final staged = transferId == null || received && _isOwnSend(transferId)
        ? null
        : _stagedMetadata.remove(transferId);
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
    if (_hydrating) _removedWhileHydrating.add(historyId);
    _persist(_entriesKey, _entryMetadata);
  }

  void clearAll() {
    _clearedWhileHydrating = _hydrating;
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
      // Writing before the saved entries are in would drop them.
      if (_hydrating) await _hydration;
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
    _hydrating = true;
    try {
      await _hydrateMap(_entriesKey, _entryMetadata);
      await _hydrateMap(_stagedKey, _stagedMetadata);
    } catch (error) {
      Zap.log(
          'TransferHistoryMetadataService: secure hydration failed: $error');
      _mergeSaved(_entryMetadata, _readMap(_entriesKey));
      _mergeSaved(_stagedMetadata, _readMap(_stagedKey));
    } finally {
      _hydrating = false;
      _removedWhileHydrating.clear();
      _clearedWhileHydrating = false;
    }
  }

  /// Reads [key] into [target], moving a plaintext copy from an older version
  /// into encrypted storage.
  Future<void> _hydrateMap(
    String key,
    Map<String, TransferHistoryMetadata> target,
  ) async {
    final encrypted = await _encryptedStorage.readJson(key);
    if (encrypted is Map) {
      _mergeSaved(target, _mapFromRaw(encrypted));
    } else {
      _mergeSaved(target, _readMap(key));
      if (target.isEmpty) return;
      await _encryptedStorage.writeJson(
        key,
        target.map((entryKey, value) => MapEntry(entryKey, value.toJson())),
      );
    }
    // Only a plaintext copy goes. Both storages normally share one container,
    // where this key now holds the encrypted entries themselves.
    if (_readMap(key).isNotEmpty) await _storage.remove(key);
  }

  /// Puts [saved] behind what was already changed since the app started.
  void _mergeSaved(
    Map<String, TransferHistoryMetadata> target,
    Map<String, TransferHistoryMetadata> saved,
  ) {
    if (_clearedWhileHydrating) return;
    final newer = Map.of(target);
    target
      ..clear()
      ..addAll(saved)
      ..removeWhere((id, _) => _removedWhileHydrating.contains(id))
      ..addAll(newer);
  }
}
