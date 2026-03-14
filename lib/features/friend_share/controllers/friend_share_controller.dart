import 'dart:async';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/transfer_request_service.dart';
import 'package:unishare_app/core/services/transfer_progress_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/transfer_session_service.dart';
import 'package:unishare_app/core/widgets/app_dialog.dart';
import 'package:unishare_app/core/widgets/app_toast.dart';

/// Handles file transfers to FRIENDS (cross-account, Internet).
///
/// Sender flow:
///   SocialNudge(friendUid) + sendRequest(RTDB) →
///   watch RTDB for accepted → WebRTC connect → sendData +
///   write RTDB progress node every 2%.
///
/// Recipient flow:
///   RTDB incomingRequests listener → dialog → acceptRequest →
///   WebRTC answer → accept data channel → watch RTDB progress node.
///
/// Each active transfer has its own row in [transfers] keyed by transferId:
///   { id, fileName, progress, status, isDownload, senderUid? }
class FriendShareController extends GetxController {
  final WebRTCManager _webRTCManager;
  final TransferRequestService _requestService;
  final TransferProgressService _progressService;
  final DeviceService _deviceService;
  final AuthService _authService;
  final TransferSessionService _sessionService;

  FriendShareController({
    WebRTCManager? webRTCManager,
    TransferRequestService? requestService,
    TransferProgressService? progressService,
    DeviceService? deviceService,
    AuthService? authService,
    TransferSessionService? sessionService,
  })  : _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _requestService = requestService ?? Get.find<TransferRequestService>(),
        _progressService =
            progressService ?? Get.find<TransferProgressService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _authService = authService ?? Get.find<AuthService>(),
        _sessionService = sessionService ?? Get.find<TransferSessionService>();

  // ── State ──────────────────────────────────────────────────────
  // transferId → transfer map. Sender and receiver each maintain their own
  // rows so both can update progress independently without collision.
  final _transfers = <String, Map<String, dynamic>>{}.obs;
  List<Map<String, dynamic>> get transfers => _transfers.values.toList();

  // Incoming request dialogs — track shown IDs to avoid duplicates.
  // Only populated when the user actually makes a decision (accept/reject)
  // so that a background RTDB trigger doesn't permanently silence a dialog.
  final Set<String> _handledRequestIds = {};
  String? _activeDialogRequestId;

  // Social nudge debounce
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};

  // Track the transferId currently active on sender-side (for onProgress binding).
  String? _activeSenderTransferId;

  @override
  void onInit() {
    super.onInit();
    _bindWebRTCCallbacks();
    _watchIncomingRequests();
    // Process any requests that already arrived before onInit was called.
    final existing = _requestService.incomingRequests;
    if (existing.isNotEmpty) {
      _handleRequests(existing);
    }
  }

  // ── Sender API ─────────────────────────────────────────────────

  /// Initiate a file transfer to a friend.
  Future<void> sendToFriend(PlatformFile file, String friendUid) async {
    final transferId = '${DateTime.now().millisecondsSinceEpoch}';
    _addTransfer(transferId, file.name, isDownload: false);
    _activeSenderTransferId = transferId;

    try {
      // 1. Create progress node FIRST so the node with recipientUid exists
      // before the recipient can start watching (avoids permission-denied).
      await _progressService.createProgressNode(
        transferId: transferId,
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
      );

      // 2. Nudge + RTDB request (include transferId so recipient watches
      //    the right progress node).
      await _nudgeFriend(friendUid, file.name);
      final requestId = await _requestService.sendRequest(
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
        senderTransferId: transferId,
      );

      _update(transferId, status: 'Waiting for friend...');

      // 3. Show a loading overlay while waiting (with 60 s timeout)
      Get.dialog(const Center(child: CircularProgressIndicator()),
          barrierDismissible: false);

      final completer = Completer<String?>();
      StreamSubscription<DatabaseEvent>? sub;
      Timer? timeout;

      sub = _requestService.watchRequest(friendUid, requestId).listen((event) {
        final data = event.snapshot.value as Map?;
        if (data == null) return;
        final status = data['status'];
        if (status == 'accepted') {
          final deviceId = data['acceptedDeviceId'] as String?;
          sub?.cancel();
          timeout?.cancel();
          completer.complete(deviceId);
        } else if (status == 'rejected' || status == 'cancelled') {
          sub?.cancel();
          timeout?.cancel();
          completer.complete(null);
        }
      });

      timeout = Timer(const Duration(seconds: 60), () {
        sub?.cancel();
        if (!completer.isCompleted) completer.complete(null);
      });

      final acceptedDeviceId = await completer.future;
      if (Get.isDialogOpen ?? false) Get.back();

      if (acceptedDeviceId == null) {
        _requestService.deleteRequest(requestId, recipientUid: friendUid);
        await _progressService.markCancelled(transferId);
        _update(transferId, status: 'Rejected or timed out');
        _scheduleCleanup(transferId);
        AppToast.info('Friend did not accept the transfer');
        return;
      }

      _requestService.deleteRequest(requestId, recipientUid: friendUid);

      // 4. WebRTC connect

      _update(transferId, status: 'Connecting...');
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        _update(transferId, status: 'Failed: no device id');
        return;
      }

      final sessionId = await _sessionService.createSession(
        recipientUid: friendUid,
        recipientDeviceId: acceptedDeviceId,
        senderDeviceId: myDeviceId,
      );

      await _webRTCManager.startConnection(acceptedDeviceId,
          targetUserId: friendUid, transferSessionId: sessionId);
      await _webRTCManager.waitUntilConnected();
      _update(transferId, status: 'Sending...');

      // 5. Send data (onProgress → updates local sender UI + RTDB node)
      await _webRTCManager.sendData(
        transferId: transferId,
        name: file.name,
        size: file.size,
        createStream: (offset) {
          if (kIsWeb) {
            return file.readStream ?? Stream.value(file.bytes!.toList());
          } else {
            return File(file.path!).openRead(offset);
          }
        },
      );

      await _progressService.markDone(transferId);
      _update(transferId, status: 'Completed', progress: 1.0);
      _scheduleCleanup(transferId);
      _activeSenderTransferId = null;
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        _update(transferId, status: 'Rate limited');
        await _progressService.markCancelled(transferId);
        _activeSenderTransferId = null;
        _scheduleCleanup(transferId);
        AppToast.info(
          'Too many requests',
          detail: e.message ?? 'Please wait a minute and try again.',
        );
        return;
      }
      _update(transferId, status: 'Failed');
      await _progressService.markCancelled(transferId);
      _activeSenderTransferId = null;
      _scheduleCleanup(transferId);
      AppToast.error('Transfer request failed', detail: e.message ?? e.code);
      Get.log('FriendShare: sendToFriend failed: ${e.code} ${e.message}');
      return;
    } catch (e) {
      _update(transferId, status: 'Failed');
      await _progressService.markCancelled(transferId);
      _activeSenderTransferId = null;
      Get.log('FriendShare: sendToFriend failed: $e');
    }
  }

  // ── Recipient flow (RTDB listener) ────────────────────────────

  void _watchIncomingRequests() {
    // Use listen() instead of ever() so we don't miss the first emission
    // if the RTDB data arrived before onInit registered the watcher.
    _requestService.incomingRequests.listen(_handleRequests);
  }

  /// Force-check pending requests. Called from NotificationService when the
  /// user taps a transfer_request notification and the app comes to foreground.
  void recheckPendingRequests() {
    _handleRequests(_requestService.incomingRequests);
  }

  void _handleRequests(List<Map<String, dynamic>> requests) {
    // If we thought a dialog was active but it's no longer open (e.g. app was
    // backgrounded and the dialog was destroyed), reset so we can re-show it.
    if (_activeDialogRequestId != null && !(Get.isDialogOpen ?? false)) {
      _activeDialogRequestId = null;
    }

    // Auto-dismiss dialog if the active request is no longer pending
    // (another device accepted, or the request was cancelled/expired).
    final activeId = _activeDialogRequestId;
    if (activeId != null) {
      final stillPending =
          requests.any((r) => r['id'] == activeId && r['status'] == 'pending');
      if (!stillPending) {
        _activeDialogRequestId = null;
        Get.closeAllSnackbars();
        if (Get.isDialogOpen ?? false) Get.back();
      }
    }

    // Show dialog for the first pending request not already handled.
    if (_activeDialogRequestId != null) return; // already showing one
    for (final req in requests) {
      final id = req['id'] as String?;
      if (id == null || req['status'] != 'pending') continue;
      if (_handledRequestIds.contains(id)) continue; // user already decided
      _activeDialogRequestId = id;
      _showIncomingRequestDialog(req);
      break;
    }
  }

  void _showIncomingRequestDialog(Map<String, dynamic> request) {
    if (Get.isDialogOpen ?? false) return;
    _activeDialogRequestId = request['id'] as String?;

    final sizeMb =
        ((request['fileSize'] as int? ?? 0) / (1024 * 1024)).toStringAsFixed(1);

    Get.dialog(
      AppDialog(
        titleText: 'Receive File?',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${request['senderName']} wants to send you:'),
            const SizedBox(height: 8),
            Text(request['fileName'] ?? ''),
            Text('$sizeMb MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final id = request['id'] as String?;
              if (id != null) _handledRequestIds.add(id);
              _activeDialogRequestId = null;
              _requestService.rejectRequest(request['id']);
              Get.back();
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              final id = request['id'] as String?;
              if (id != null) _handledRequestIds.add(id);
              _activeDialogRequestId = null;
              Get.back();
              _acceptRequest(request);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _acceptRequest(Map<String, dynamic> request) async {
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error('Device not ready', detail: 'Please try again in a moment.');
      return;
    }

    // Pre-authorize so WebRTC skips its own accept dialog.
    _webRTCManager.setAutoAcceptNext();
    try {
      await _requestService.acceptRequest(request['id'], deviceId);
    } on FirebaseFunctionsException catch (e) {
      AppToast.error('Accept failed', detail: e.message ?? e.code);
      Get.log('FriendShare: acceptRequest failed: ${e.code} ${e.message}');
      return;
    } catch (e) {
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('FriendShare: acceptRequest failed: $e');
      return;
    }

    // Create a recipient-side transfer row.
    final transferId = '${DateTime.now().millisecondsSinceEpoch}_recv';
    _addTransfer(transferId, request['fileName'] ?? '', isDownload: true);
    _update(transferId, status: 'Waiting for sender...');

    // Watch the sender's RTDB progress node for real-time progress.
    // The sender embeds its own transferId in the request so we read the
    // correct key (not the RTDB push ID which is different).
    final senderUid = request['senderId'] as String?;
    final senderTransferId = request['senderTransferId'] as String?;
    if (senderUid != null && senderTransferId != null) {
      _progressService.watchProgress(
        senderUid: senderUid,
        transferId: senderTransferId,
        onProgress: (p) => _update(transferId, progress: p),
        onStatus: (s) {
          if (s == 'done') {
            _update(transferId, status: 'Completed', progress: 1.0);
            _progressService.cancelWatch(senderTransferId);
            _scheduleCleanup(transferId);
          } else if (s == 'cancelled') {
            _update(transferId, status: 'Cancelled');
            _progressService.cancelWatch(senderTransferId);
            _scheduleCleanup(transferId);
          } else {
            _update(transferId, status: 'Receiving...');
          }
        },
      );
    }

    AppToast.info('Waiting for connection…', detail: 'Transfer accepted');
  }

  // ── WebRTC callbacks ──────────────────────────────────────────

  void _bindWebRTCCallbacks() {
    _webRTCManager.onProgress = (progress) {
      final id = _activeSenderTransferId;
      if (id == null) return;
      _update(id, progress: progress);
      // Also push to RTDB so recipient sees it.
      _progressService.updateProgress(id, progress);
    };

    _webRTCManager.onFileReceived = (path) {
      // Receiver side — find the active download row.
      final activeId = _firstDownloadInProgress();
      if (activeId != null) {
        _update(activeId, status: 'Completed', progress: 1.0);
        _scheduleCleanup(activeId);
      }
      Get.dialog(AppDialog(
        titleText: 'File Received',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('File saved to:'),
            const SizedBox(height: 8),
            SelectableText(path,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('OK')),
        ],
      ));
    };
  }

  String? _firstDownloadInProgress() {
    for (final entry in _transfers.entries) {
      final t = entry.value;
      if (t['isDownload'] == true &&
          t['status'] != 'Completed' &&
          t['status'] != 'Cancelled' &&
          t['status'] != 'Failed') {
        return entry.key;
      }
    }
    return null;
  }

  // ── Internal helpers ──────────────────────────────────────────

  void _addTransfer(String id, String fileName, {required bool isDownload}) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transfers[id] = {
      'id': id,
      'fileName': fileName,
      'status': 'Initialising...',
      'progress': 0.0,
      'isDownload': isDownload,
    };
  }

  void _update(String id, {String? status, double? progress}) {
    final t = _transfers[id];
    if (t == null) return;
    if (status != null) t['status'] = status;
    if (progress != null) t['progress'] = progress;
    _transfers.refresh();
  }

  void _scheduleCleanup(String id) {
    Future.delayed(const Duration(seconds: 30), () => _transfers.remove(id));
  }

  Future<void> _nudgeFriend(String friendUid, String filename) async {
    final lastNudge = _lastNudgeTimes[friendUid];
    if (lastNudge != null &&
        DateTime.now().difference(lastNudge).inSeconds <
            _nudgeDebounceSeconds) {
      return;
    }
    try {
      await FirebaseFunctions.instance.httpsCallable('SocialNudge').call({
        'senderId': _authService.currentUser?.uid,
        'recipientUid': friendUid,
        'filename': filename,
      });
      _lastNudgeTimes[friendUid] = DateTime.now();
    } catch (e) {
      Get.log('FriendShare: nudge failed (non-fatal): $e');
    }
  }

  @override
  void onClose() {
    _progressService.onClose();
    super.onClose();
  }
}
