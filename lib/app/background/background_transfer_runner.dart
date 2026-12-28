import 'package:intl/intl.dart' show NumberFormat;
import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:zap/shared/services/device/device_installation_identity.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_approvals.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/background/background_transfer_job_store.dart';

class BackgroundTransferRunner {
  final ServiceInstance service;
  static const _liveChannel = MethodChannel('zap/live_updates');
  static bool _isDraining = false;

  BackgroundTransferRunner({required this.service});

  Future<void> drainPendingAccepts() async {
    if (_isDraining) return;
    final store = BackgroundTransferJobStore();
    _isDraining = true;
    try {
      final jobs = store.loadPendingAccepts();
      Zap.log(
          'BackgroundTransferRunner: Processing ${jobs.length} pending accept jobs');

      for (final job in jobs) {
        try {
          await _processJob(job);
          store.complete(job);
        } catch (e) {
          Zap.log(
              'BackgroundTransferRunner: Error processing job ${job.requestId}: $e');
          await _postLiveFailed(job);
        }
      }
    } finally {
      _isDraining = false;
    }
  }

  Future<void> _processJob(BackgroundAcceptJob job) async {
    // 1. Gate: is background receive enabled & is sender trusted?
    if (!_isAllowed(job)) {
      await _postLiveFailed(job);
      return;
    }

    final transferIdSeed = job.requestId.trim().isNotEmpty
        ? job.requestId.trim()
        : '${job.senderId ?? 'sender'}:${job.filename}';
    final liveTransferId = 'req:$transferIdSeed';

    // 2. Update live notification to "Connecting..."
    await _postLiveUpdate(
      liveTransferId: liveTransferId,
      filename: job.filename,
      body: AppCopy.text('uie6cbf045'),
      indeterminate: true,
    );

    // 3. Resolve pending transfer request via Firestore/RTDB
    final requestService = Zap.find<TransferRequestService>();
    await requestService.refreshPendingRequests();

    final request = _matchRequest(job, requestService.incomingRequests);
    if (request == null) {
      Zap.log(
          'BackgroundTransferRunner: Match request not found for requestId: ${job.requestId}');
      await _postLiveFailed(job);
      return;
    }

    if (!canAcceptInBackground(job, request)) {
      Zap.log('BackgroundTransferRunner: Request needs the in-app dialog.');
      await _askToOpenApp(job, liveTransferId);
      return;
    }

    // 4. Get device ID
    final myDeviceId =
        await DeviceInstallationIdentity.android.requireExisting();

    // 5. Setup WebRTC auto-accept
    final webrtc = Zap.find<WebRTCManager>();
    await webrtc.init(myDeviceId);
    webrtc.approveIncomingFiles(approvedIncomingFiles(request),
        senderUid: request.senderId);

    // Listen before accepting: the sender may complete a small transfer quickly.
    final watch = _BackgroundReceiveWatch(
      this,
      webrtc,
      job,
      request,
      liveTransferId,
    )..start();

    try {
      await requestService.acceptRequest(
        request.id,
        myDeviceId,
        acceptedSenderTransferIds: [request.senderTransferId ?? ''],
      );
      final success = await watch.completer.future;

      if (success) {
        await _postLiveCompleted(job, liveTransferId);
      } else {
        await _cancelStalledReceive(webrtc, request);
        await _postLiveFailed(job);
      }
    } finally {
      watch.dispose();
    }
  }

  bool _isAllowed(BackgroundAcceptJob job) {
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    if (!receivePrefs.backgroundReceiveEnabled) {
      Zap.log('BackgroundTransferRunner: Background receive disabled.');
      return false;
    }
    if (!receivePrefs.trustedFriendIds.contains(job.senderId)) {
      Zap.log(
          'BackgroundTransferRunner: Sender ${job.senderId} not in trusted friend list.');
      return false;
    }
    return true;
  }

  /// Swaps the live "Connecting" update for a notification that opens the app.
  Future<void> _askToOpenApp(
      BackgroundAcceptJob job, String liveTransferId) async {
    try {
      await _liveChannel.invokeMethod<void>(
          'cancelLiveTransfer', liveTransferId);
    } catch (e) {
      Zap.log('BackgroundTransferRunner: Could not clear live update: $e');
    }
    try {
      await showOpenAppToAcceptNotification(
        requestId: job.requestId,
        senderId: job.senderId,
        filename: job.filename,
      );
    } catch (e) {
      Zap.log('BackgroundTransferRunner: Could not ask to open the app: $e');
    }
  }

  Future<void> _cancelStalledReceive(
    WebRTCManager webrtc,
    TransferRequest request,
  ) async {
    Zap.log('BackgroundTransferRunner: Transfer stalled; cancelling it.');
    try {
      await webrtc.cancelActiveTransfer(
        transferId: request.senderTransferId,
        actor: 'system',
        reason: 'background_receive_stalled',
      );
    } catch (error) {
      Zap.log(
          'BackgroundTransferRunner: Could not cancel stalled transfer: $error');
    }
  }

  TransferRequest? _matchRequest(
      BackgroundAcceptJob job, List<TransferRequest> requests) {
    // Only the request the user tapped; another one from the same sender with
    // the same file name may hold other files.
    final requestId = job.requestId.trim();
    if (requestId.isEmpty) return null;
    for (final req in requests) {
      if (req.id == requestId) return req;
    }
    return null;
  }

  Future<void> _postLiveUpdate({
    required String liveTransferId,
    required String filename,
    required String body,
    int? progressPercent,
    required bool indeterminate,
    String? shortCriticalText,
  }) async {
    try {
      await _liveChannel
          .invokeMethod<void>('upsertLiveTransfer', <String, dynamic>{
        'transferId': liveTransferId,
        'title': filename,
        'body': body,
        if (progressPercent != null) 'progressPercent': progressPercent,
        'indeterminate': indeterminate,
        'ongoing': true,
        if (shortCriticalText != null) 'shortCriticalText': shortCriticalText,
        'whenEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      Zap.log(
          'BackgroundTransferRunner: Failed to update live notification: $e');
    }
  }

  Future<void> _postLiveCompleted(
      BackgroundAcceptJob job, String liveTransferId) async {
    try {
      await _liveChannel
          .invokeMethod<void>('completeLiveTransfer', <String, dynamic>{
        'transferId': liveTransferId,
        'title': job.filename,
        'body': AppCopy.text('ui9ddc09b'),
        'ongoing': false,
        'whenEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      Zap.log(
          'BackgroundTransferRunner: Failed to complete live notification: $e');
    }
  }

  Future<void> _postLiveFailed(BackgroundAcceptJob job) async {
    final transferIdSeed = job.requestId.trim().isNotEmpty
        ? job.requestId.trim()
        : '${job.senderId ?? 'sender'}:${job.filename}';
    final liveTransferId = 'req:$transferIdSeed';

    try {
      await _liveChannel
          .invokeMethod<void>('failLiveTransfer', <String, dynamic>{
        'transferId': liveTransferId,
        'title': job.filename,
        'body': AppCopy.text('ui7f9bd4c'),
        'ongoing': false,
        'whenEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      Zap.log('BackgroundTransferRunner: Failed to fail live notification: $e');
    }
  }

  String _percent(int value) {
    try {
      return NumberFormat.percentPattern(AppCopy.language).format(value / 100);
    } catch (_) {
      return '$value%';
    }
  }
}

/// Whether [request] may be accepted without showing its file list: it comes
/// from the sender of the notification, starts with the file named there,
/// matches the count and size shown (when known), and holds nothing
/// [AutoAcceptGuard] wants a person to see.
@visibleForTesting
bool canAcceptInBackground(BackgroundAcceptJob job, TransferRequest request) {
  if (request.senderId != job.senderId) return false;
  final files = request.files;
  final names = files.isEmpty
      ? [request.fileName ?? '']
      : [for (final file in files) file.fileName];
  // The notification named the first file; a different one was never shown.
  if (names.first != job.filename) return false;
  final listedBytes = files.isEmpty
      ? request.fileSize ?? 0
      : files.fold<int>(0, (total, file) => total + file.fileSize);
  final totalBytes = math.max(listedBytes, request.totalSize ?? 0);
  if (job.fileCount != null && job.fileCount != names.length) return false;
  if (job.totalSize != null && job.totalSize != totalBytes) return false;
  return AutoAcceptGuard.canAutoAccept(
    fileNames: names,
    totalBytes: totalBytes,
  );
}

/// Follows one background receive: resolves [completer] with the outcome,
/// gives up after two quiet minutes, and posts throttled progress updates to
/// the live notification.
class _BackgroundReceiveWatch {
  _BackgroundReceiveWatch(
    this._runner,
    this._webrtc,
    this._job,
    this._request,
    this._liveTransferId,
  );

  final BackgroundTransferRunner _runner;
  final WebRTCManager _webrtc;
  final BackgroundAcceptJob _job;
  final TransferRequest _request;
  final String _liveTransferId;
  final Completer<bool> completer = Completer<bool>();
  Timer? _inactivityTimer;
  Timer? _notificationTimer;
  int _latestProgressPercent = -1;
  int _postedProgressPercent = -1;
  DateTime _lastNotificationUpdate = DateTime.fromMillisecondsSinceEpoch(0);
  late final void Function(String, double) _progressListener = _onProgress;
  late final void Function(WebRTCTransferFinalization) _finalizedListener =
      _onFinalized;

  void start() {
    _webrtc.addProgressListener(_progressListener);
    _webrtc.addTransferFinalizedListener(_finalizedListener);
    _resetInactivityTimer();
    _notificationTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _postProgress(),
    );
  }

  void dispose() {
    _inactivityTimer?.cancel();
    _notificationTimer?.cancel();
    _webrtc.removeProgressListener(_progressListener);
    _webrtc.removeTransferFinalizedListener(_finalizedListener);
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(const Duration(minutes: 2), () {
      if (!completer.isCompleted) completer.complete(false);
    });
  }

  // We register progress listener to push updates to Android status bar/Live Activity
  void _onProgress(String transferId, double progress) {
    if (transferId == _request.senderTransferId) {
      final progressPercent = (progress.clamp(0.0, 1.0) * 100).round();
      _resetInactivityTimer();
      _latestProgressPercent = progressPercent;
    }
  }

  void _onFinalized(WebRTCTransferFinalization finalization) {
    if (finalization.transferId == _request.senderTransferId &&
        !completer.isCompleted) {
      completer.complete(finalization.isCompleted);
    }
  }

  void _postProgress() {
    if (_latestProgressPercent == _postedProgressPercent) return;
    final now = DateTime.now();
    if (now.difference(_lastNotificationUpdate) < const Duration(seconds: 1)) {
      return;
    }
    _postedProgressPercent = _latestProgressPercent;
    _lastNotificationUpdate = now;
    unawaited(_runner._postLiveUpdate(
      liveTransferId: _liveTransferId,
      filename: _job.filename,
      body: '${AppCopy.text('uia4392345')} · '
          '${_runner._percent(_latestProgressPercent)}',
      progressPercent: _latestProgressPercent,
      indeterminate: false,
      shortCriticalText: _runner._percent(_latestProgressPercent),
    ));
  }
}
