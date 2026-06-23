import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/background/background_transfer_job_store.dart';

class BackgroundTransferRunner {
  final ServiceInstance service;
  static const _liveChannel = MethodChannel('zap/live_updates');

  BackgroundTransferRunner({required this.service});

  Future<void> drainPendingAccepts() async {
    final store = BackgroundTransferJobStore();
    final jobs = store.consumePendingAccepts();
    Zap.log('BackgroundTransferRunner: Processing ${jobs.length} pending accept jobs');

    for (final job in jobs) {
      try {
        await _processJob(job);
      } catch (e) {
        Zap.log('BackgroundTransferRunner: Error processing job ${job.requestId}: $e');
        await _postLiveFailed(job, reason: e.toString());
      }
    }
  }

  Future<void> _processJob(BackgroundAcceptJob job) async {
    // 1. Gate: is background receive enabled & is sender trusted?
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    if (!receivePrefs.backgroundReceiveEnabled) {
      Zap.log('BackgroundTransferRunner: Background receive disabled.');
      return;
    }
    final isTrusted = receivePrefs.trustedFriendIds.contains(job.senderId);
    if (!isTrusted) {
      Zap.log('BackgroundTransferRunner: Sender ${job.senderId} not in trusted friend list.');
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
      body: 'Connecting...',
      indeterminate: true,
      shortCriticalText: 'Link',
    );

    // 3. Resolve pending transfer request via Firestore/RTDB
    final requestService = Zap.find<TransferRequestService>();
    await requestService.refreshPendingRequests();

    final request = _matchRequest(job, requestService.incomingRequests);
    if (request == null) {
      Zap.log('BackgroundTransferRunner: Match request not found for requestId: ${job.requestId}');
      await _postLiveFailed(job, reason: 'Request expired or not found');
      return;
    }

    // 4. Get device ID
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    final myDeviceId = androidInfo.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

    // 5. Setup WebRTC auto-accept
    final webrtc = Zap.find<WebRTCManager>();
    await webrtc.init(myDeviceId);
    webrtc.setAutoAcceptNext();

    // 6. Accept request via Cloud Function
    // The sender will start WebRTC connection negotiation when we accept
    await requestService.acceptRequest(
      request.id,
      myDeviceId,
      acceptedSenderTransferIds: [request.senderTransferId ?? ''],
    );

    // 7. Wait for transfer completion
    final completer = Completer<bool>();
    
    // We register progress listener to push updates to Android status bar/Live Activity
    void onProgress(String transferId, double progress) {
      if (transferId == request.senderTransferId) {
        final progressPercent = (progress.clamp(0.0, 1.0) * 100).round();
        _postLiveUpdate(
          liveTransferId: liveTransferId,
          filename: job.filename,
          body: 'Receiving... $progressPercent%',
          progressPercent: progressPercent,
          indeterminate: false,
          shortCriticalText: '$progressPercent%',
        );
      }
    }

    void onFinalized(WebRTCTransferFinalization finalization) {
      if (finalization.transferId == request.senderTransferId) {
        completer.complete(finalization.isCompleted);
      }
    }

    webrtc.addProgressListener(onProgress);
    webrtc.addTransferFinalizedListener(onFinalized);

    try {
      // 5-minute timeout for the whole WebRTC transfer process
      final success = await completer.future.timeout(
        const Duration(minutes: 5),
        onTimeout: () {
          Zap.log('BackgroundTransferRunner: Transfer timed out.');
          return false;
        },
      );

      if (success) {
        await _postLiveCompleted(job, liveTransferId);
      } else {
        await _postLiveFailed(job, reason: 'Transfer failed or cancelled');
      }
    } finally {
      webrtc.removeProgressListener(onProgress);
      webrtc.removeTransferFinalizedListener(onFinalized);
    }
  }

  TransferRequest? _matchRequest(BackgroundAcceptJob job, List<TransferRequest> requests) {
    for (final req in requests) {
      if (req.id == job.requestId) return req;
    }
    for (final req in requests) {
      if (req.senderId == job.senderId && req.fileName == job.filename) {
        return req;
      }
    }
    return null;
  }

  Future<void> _postLiveUpdate({
    required String liveTransferId,
    required String filename,
    required String body,
    int? progressPercent,
    required bool indeterminate,
    required String shortCriticalText,
  }) async {
    try {
      await _liveChannel.invokeMethod<void>('upsertLiveTransfer', <String, dynamic>{
        'transferId': liveTransferId,
        'title': filename,
        'body': body,
        if (progressPercent != null) 'progressPercent': progressPercent,
        'indeterminate': indeterminate,
        'ongoing': true,
        'shortCriticalText': shortCriticalText,
        'whenEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      Zap.log('BackgroundTransferRunner: Failed to update live notification: $e');
    }
  }

  Future<void> _postLiveCompleted(BackgroundAcceptJob job, String liveTransferId) async {
    try {
      await _liveChannel.invokeMethod<void>('completeLiveTransfer', <String, dynamic>{
        'transferId': liveTransferId,
        'title': job.filename,
        'body': 'Saved successfully',
        'ongoing': false,
        'shortCriticalText': 'Done',
        'whenEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      Zap.log('BackgroundTransferRunner: Failed to complete live notification: $e');
    }
  }

  Future<void> _postLiveFailed(BackgroundAcceptJob job, {required String reason}) async {
    final transferIdSeed = job.requestId.trim().isNotEmpty
        ? job.requestId.trim()
        : '${job.senderId ?? 'sender'}:${job.filename}';
    final liveTransferId = 'req:$transferIdSeed';

    try {
      await _liveChannel.invokeMethod<void>('failLiveTransfer', <String, dynamic>{
        'transferId': liveTransferId,
        'title': job.filename,
        'body': 'Failed: $reason',
        'ongoing': false,
        'shortCriticalText': 'Fail',
        'whenEpochMs': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      Zap.log('BackgroundTransferRunner: Failed to fail live notification: $e');
    }
  }
}
