part of '../remote_share_workflow.dart';

class _DirectTransferBatchRuntime {
  _DirectTransferBatchRuntime({
    required this.controller,
    required this.entries,
    required this.targetUid,
    required this.targetDeviceId,
    required this.displayName,
    required this.telemetryType,
    required this.preference,
    required this.sameLocalNetworkHint,
    this.friendRequestId,
  })  : entryIds =
            entries.map((entry) => entry.transferId).toList(growable: false),
        target = DirectTransferTarget(
          recipientUid: targetUid,
          recipientDeviceId: targetDeviceId,
          displayName: displayName,
          preference: preference,
          sameLocalNetworkHint: sameLocalNetworkHint,
          friendRequestId: friendRequestId,
        );

  final _RemoteShareStateMixin controller;
  final List<_DirectTransferBatchEntry> entries;
  final String targetUid;
  final String targetDeviceId;
  final String displayName;
  final String telemetryType;
  final DirectTransferPreference preference;
  final bool? sameLocalNetworkHint;
  final String? friendRequestId;
  final List<String> entryIds;
  final DirectTransferTarget target;

  late final Set<String> remainingIds = entryIds.toSet();

  String get nudgeFileName =>
      entries.length == 1 ? entries.first.file.name : '${entries.length} files';

  /// Ends entries still open after a cancelled local send; no fallback.
  Future<void> cancelRemaining() async {
    for (final entry in remainingEntries()) {
      remainingIds.remove(entry.transferId);
      await controller._progressService.markCancelled(entry.transferId);
      controller._handleTransferFinalized(WebRTCTransferFinalization(
          transferId: entry.transferId,
          status: 'cancelled',
          detail: AppCopy.text('ui7cbb7401')));
    }
  }

  List<_DirectTransferBatchEntry> remainingEntries() {
    return entries
        .where((entry) => remainingIds.contains(entry.transferId))
        .toList(growable: false);
  }

  void syncBatchMetadata() {
    for (var i = 0; i < entries.length; i += 1) {
      final index = controller._activeRemoteTransfers
          .indexWhere((item) => item.id == entries[i].transferId);
      if (index == -1) continue;
      controller._activeRemoteTransfers[index] =
          controller._activeRemoteTransfers[index].copyWith(
        targetLabel: displayName,
        batchIndex: i + 1,
        batchCount: entries.length,
      );
    }
  }

  final Map<String, String> _lastStatus = {};
  final Map<String, String?> _lastDetail = {};

  void updateRemaining(String status, {String? detail}) {
    for (final transferId in entryIds) {
      if (!remainingIds.contains(transferId)) continue;
      if (_lastStatus[transferId] == status &&
          _lastDetail[transferId] == detail) {
        continue;
      }
      _lastStatus[transferId] = status;
      _lastDetail[transferId] = detail;

      controller._updateTransfer(transferId, status: status, detail: detail);
      if (controller._transferSessionIds.containsKey(transferId)) {
        controller._setLiveCancelAction(transferId);
      }
      final index = controller._activeRemoteTransfers
          .indexWhere((t) => t.id == transferId);
      if (index != -1 &&
          !controller._activeRemoteTransfers[index].phase.isTerminal) {
        unawaited(controller._progressService.markConnecting(transferId));
      }
    }
  }

  void trackRemainingEvent(String event, {Map<String, dynamic>? data}) {
    for (final transferId in entryIds) {
      if (!remainingIds.contains(transferId)) continue;
      controller._telemetry.event(transferId, event, data: data ?? const {});
    }
  }

  Future<void> failRemaining({
    required Iterable<_DirectTransferBatchEntry> failedEntries,
    required String status,
    required String detail,
    required String telemetryEnd,
    TransferFailureReason? failureReason,
    String? toastTitle,
    String? toastDetail,
  }) async {
    for (final entry in failedEntries) {
      await controller._progressService.markFailed(entry.transferId, detail);
    }
    _failDirectTransferEntries(
      controller,
      failedEntries,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      status: status,
      detail: detail,
      failureReason: failureReason,
      telemetryEnd: telemetryEnd,
    );
    if (toastTitle != null) {
      AppToast.error(toastTitle, detail: toastDetail ?? detail);
    }
  }
}
