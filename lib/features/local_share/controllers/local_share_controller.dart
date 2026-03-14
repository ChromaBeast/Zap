import 'dart:async';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/services/transfer_session_service.dart';
import 'package:unishare_app/core/widgets/app_dialog.dart';
import 'package:unishare_app/core/widgets/app_toast.dart';

/// Handles file transfers between devices on the SAME account (local / LAN).
///
/// Flow:
///  Sender picks file → SocialNudge(selfUid) → WebRTC startConnection →
///  Receiver gets push / in-app dialog → accept → both sides see progress.
///
/// Progress is tracked locally on each device via WebRTCManager.onProgress.
/// No RTDB progress node needed — both sides track independently.
class LocalShareController extends GetxController {
  final WebRTCManager _webRTCManager;
  final AuthService _authService;
  final DeviceService _deviceService;
  final TransferSessionService _sessionService;

  LocalShareController({
    WebRTCManager? webRTCManager,
    AuthService? authService,
    DeviceService? deviceService,
    TransferSessionService? sessionService,
  })  : _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _sessionService = sessionService ?? Get.find<TransferSessionService>();

  // ─── Transfer State ───────────────────────────────────────────
  // Key: transferId → transfer map.
  // We use a map so sender and receiver can each track ANY number of
  // concurrent transfers without a single-string ID collision.
  final _transfers = <String, Map<String, dynamic>>{}.obs;
  List<Map<String, dynamic>> get transfers => _transfers.values.toList();

  // Social Nudge debounce per device
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};

  @override
  void onInit() {
    super.onInit();
    _bindWebRTCCallbacks();
  }

  void _bindWebRTCCallbacks() {
    // onProgress fires for BOTH sender (sendData) and receiver (_handleIncomingChunk)
    _webRTCManager.onProgress = (progress) {
      final activeId = _activeTransferId();
      if (activeId == null) return;
      _update(activeId, progress: progress);
      if (progress >= 1.0) _scheduleCleanup(activeId);
    };

    _webRTCManager.onFileReceived = (path) {
      final activeId = _activeTransferId();
      if (activeId != null) {
        _update(activeId, status: 'Completed', progress: 1.0);
        _scheduleCleanup(activeId);
      }
    };

    _webRTCManager.onResume = (receivedBytes, totalBytes) {
      final activeId = _activeTransferId();
      if (activeId == null || totalBytes <= 0) return;
      final pct = ((receivedBytes / totalBytes) * 100).clamp(0, 100);
      _update(activeId, status: 'Resuming... ${pct.toStringAsFixed(0)}%');
    };

    _webRTCManager.onIncomingFileRequest = (fileName, deviceId, size) {
      _showAcceptDialog(fileName, deviceId, size);
    };
  }

  String? _activeTransferId() {
    for (final entry in _transfers.entries) {
      final status = entry.value['status'] as String? ?? '';
      if (status != 'Completed' &&
          status != 'Failed' &&
          status != 'Cancelled') {
        return entry.key;
      }
    }
    return null;
  }

  // ─── Sender-side API ──────────────────────────────────────────

  /// Send a file to another device on the same account (LAN WebRTC).
  Future<void> sendToDevice(PlatformFile file, DeviceModel device) async {
    final transferId = '${DateTime.now().millisecondsSinceEpoch}';
    _addTransfer(transferId, file.name, isDownload: false);

    // Nudge own device so the receiver app comes to foreground.
    await _nudgeSelf(device.id, file.name);

    try {
      final myUid = _authService.currentUser?.uid;
      final myDeviceId = _deviceService.currentDeviceId;
      if (myUid == null || myDeviceId == null) {
        _update(transferId, status: 'Failed: not ready');
        return;
      }

      final sessionId = await _sessionService.createSession(
        recipientUid: myUid,
        recipientDeviceId: device.id,
        senderDeviceId: myDeviceId,
      );

      await _webRTCManager.startConnection(device.id,
          targetUserId: myUid, transferSessionId: sessionId);
      _update(transferId, status: 'Connecting...');
      await _webRTCManager.waitUntilConnected();
      _update(transferId, status: 'Waiting for acceptance...');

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
    } catch (e) {
      _update(transferId, status: 'Failed: ${e.toString().split('\n').first}');
      Get.log('LocalShare: sendToDevice failed: $e');
    }
  }

  // ─── Receiver-side ────────────────────────────────────────────

  void _showAcceptDialog(String fileName, String deviceId, int size) {
    final transferId = '${DateTime.now().millisecondsSinceEpoch}_recv';
    _addTransfer(transferId, fileName, isDownload: true);

    Get.dialog(
      _LocalAcceptDialog(
        fileName: fileName,
        deviceId: deviceId,
        size: size,
        onAccept: () {
          _webRTCManager.acceptIncomingTransfer();
          _update(transferId, status: 'Downloading...');
          AppToast.loading('Downloading $fileName…');
        },
        onReject: () {
          _webRTCManager.rejectIncomingTransfer();
          _update(transferId, status: 'Rejected');
          _scheduleCleanup(transferId);
        },
      ),
      barrierDismissible: false,
    );
  }

  // ─── helpers ──────────────────────────────────────────────────

  void _addTransfer(String id, String fileName, {required bool isDownload}) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transfers[id] = {
      'id': id,
      'fileName': fileName,
      'status': 'Connecting…',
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

  Future<void> _nudgeSelf(String deviceId, String filename) async {
    final lastNudge = _lastNudgeTimes[deviceId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) return;
    }
    try {
      final uid = _authService.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFunctions.instance.httpsCallable('SocialNudge').call({
        'senderId': uid,
        'recipientUid': uid,
        'filename': filename,
      });
      _lastNudgeTimes[deviceId] = DateTime.now();
    } catch (e) {
      Get.log('LocalShare: nudge failed (non-fatal): $e');
    }
  }
}

// ─── Reusable accept dialog ────────────────────────────────────────────────

class _LocalAcceptDialog extends StatelessWidget {
  final String fileName;
  final String deviceId;
  final int size;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _LocalAcceptDialog({
    required this.fileName,
    required this.deviceId,
    required this.size,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final sizeMb = (size / (1024 * 1024)).toStringAsFixed(2);
    return AppDialog(
      titleText: 'Incoming File',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Device: $deviceId'),
          const SizedBox(height: 6),
          Text('File: $fileName'),
          Text('Size: $sizeMb MB'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
            onReject();
          },
          child: const Text('Reject', style: TextStyle(color: Colors.red)),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            onAccept();
          },
          child: const Text('Accept'),
        ),
      ],
    );
  }
}
