part of 'offline_nearby_service.dart';

final Expando<Set<String>> _offlineNearbyCallerOwnedIds =
    Expando<Set<String>>();

extension OfflineNearbyRecovery on OfflineNearbyService {
  TransferRecoveryService get _recovery => Zap.find<TransferRecoveryService>();

  /// Ids whose recovery job belongs to the calling flow (it shares them and
  /// its job id); nearby must not overwrite, update or clear that job.
  Set<String> get _callerOwnedRecoveryIds =>
      _offlineNearbyCallerOwnedIds[this] ??= <String>{};

  Iterable<String> _nearbyOwned(Iterable<String> ids) =>
      ids.where((id) => !_callerOwnedRecoveryIds.contains(id));

  void _rememberNearbyRecovery(
    OfflineNearbyPeer peer,
    List<_OfflineNearbyOutgoingFile> descriptors,
  ) {
    if (_nearbyOwned([descriptors.first.transferId]).isEmpty) return;
    _recovery.upsertJob(
      TransferRecoveryJob(
        jobId: descriptors.first.transferId,
        kind: TransferRecoveryKind.offlineNearby,
        files: descriptors
            .map((item) => TransferRecoveryFile.fromShareableFile(
                  item.file,
                  item.transferId,
                ))
            .toList(growable: false),
        updatedAt: DateTime.now(),
        status: 'Interrupted',
        detail: AppCopy.text('ui1a22b397'),
        metadata: {
          'peerUid': peer.uid,
          'peerDisplayName': peer.displayName,
          'peerDeviceId': peer.deviceId,
          'peerPublicKey': peer.publicKey,
          'peerAddress': peer.address,
          'peerPort': peer.port,
        },
      ),
    );
  }

  void _updateNearbyRecovery(
    Iterable<String> transferIds, {
    required String status,
    String? detail,
  }) {
    String? firstId;
    for (final id in _nearbyOwned(transferIds)) {
      firstId = id;
      break;
    }
    if (firstId == null) return;
    final job = _recovery.jobForTransferId(firstId);
    if (job == null) return;
    _recovery.updateJob(job.jobId, status: status, detail: detail);
  }

  void _clearNearbyRecovery(Iterable<String> transferIds) {
    _recovery.removeTransferIds(_nearbyOwned(transferIds));
  }

  /// Removes these files from nearby jobs only, keeping other files and any
  /// recovery entries the calling flow holds for the same transfer ids.
  void _dropNearbyRecoveryJob(Iterable<String> transferIds) {
    final ids = _nearbyOwned(transferIds).toSet();
    if (ids.isEmpty) return;
    for (final job
        in _recovery.jobsForKind(TransferRecoveryKind.offlineNearby).toList()) {
      if (!job.files.any((file) => ids.contains(file.transferId))) continue;
      final remaining = job.removeTransferIds(ids);
      if (remaining.isEmpty) {
        _recovery.removeJob(job.jobId);
      } else {
        _recovery.upsertJob(remaining);
      }
    }
  }

  void _restoreNearbyRecoveryTransfers() {
    for (final job
        in _recovery.jobsForKind(TransferRecoveryKind.offlineNearby)) {
      final recoverable = job.files.where((file) => file.existsSync).toList();
      if (recoverable.length != job.files.length) {
        _recovery.updateJob(
          job.jobId,
          files: recoverable,
          detail: recoverable.isEmpty
              ? AppCopy.text('uie8a961bd')
              : AppCopy.text('ui18c6da5f'),
        );
      }
      final filesToShow = recoverable.isEmpty ? job.files : recoverable;
      final status =
          recoverable.isEmpty ? 'Source file missing' : 'Interrupted';
      final detail = recoverable.isEmpty
          ? 'The original files are no longer available.'
          : (job.detail ?? 'App closed before the transfer finished.');
      for (var i = 0; i < filesToShow.length; i += 1) {
        final file = filesToShow[i];
        _addTransfer(ActiveTransfer(
          routeLabel: 'Nearby',
          id: file.transferId,
          fileName: file.fileName,
          status: status,
          progress: 0.0,
          isDownload: false,
          detail: detail,
          targetLabel: job.stringMeta('peerDisplayName') ?? 'Nearby device',
          batchIndex: i + 1,
          batchCount: filesToShow.length,
          phase: TransferUiPhase.failed,
        ));
        _setTransferActions(
          file.transferId,
          primaryLabel: recoverable.isEmpty
              ? AppCopy.text('ui265915f3')
              : AppCopy.text('ui8036af59'),
          primaryAction: () {
            if (recoverable.isEmpty) {
              _dismissRecoveredNearbyJob(job);
              return;
            }
            unawaited(_retryRecoveredNearbyJob(job.jobId));
          },
          secondaryLabel:
              recoverable.isEmpty ? null : AppCopy.text('ui265915f3'),
          secondaryAction: recoverable.isEmpty
              ? null
              : () => _dismissRecoveredNearbyJob(job),
        );
      }
    }
  }

  Future<void> _retryRecoveredNearbyJob(String jobId) async {
    TransferRecoveryJob? job;
    for (final item in _recovery.jobs) {
      if (item.jobId == jobId) {
        job = item;
        break;
      }
    }
    if (job == null) return;
    final files = job.files.where((file) => file.existsSync).toList();
    if (files.isEmpty) {
      _dismissRecoveredNearbyJob(job);
      return;
    }
    await sendFilesToPeer(
      OfflineNearbyPeer(
        uid: job.stringMeta('peerUid') ?? '',
        displayName: job.stringMeta('peerDisplayName') ?? 'Nearby device',
        deviceId: job.stringMeta('peerDeviceId') ?? '',
        publicKey: job.stringMeta('peerPublicKey') ?? '',
        expiresAt: DateTime.now().add(const Duration(minutes: 15)),
        address: job.stringMeta('peerAddress') ?? '',
        port: job.intMeta('peerPort') ?? OfflineNearbyService._discoveryPort,
        visibility: 'nearby',
      ),
      files.map((file) => file.toShareableFile()).toList(growable: false),
      transferIds: files.map((file) => file.transferId).toList(growable: false),
    );
  }

  void _dismissRecoveredNearbyJob(TransferRecoveryJob job) {
    _clearNearbyRecovery(job.files.map((file) => file.transferId));
    for (final file in job.files) {
      _dismissTransfer(file.transferId);
    }
  }
}
