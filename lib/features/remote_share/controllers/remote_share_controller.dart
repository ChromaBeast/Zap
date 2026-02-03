import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'dart:io' show File;
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/webrtc_manager.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/core/models/device_model.dart';

class RemoteShareController extends GetxController {
  final AuthService _authService;
  final DeviceService _deviceService;
  RemoteShareController({
    AuthService? authService,
    DeviceService? deviceService,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>();

  WebRTCManager get _webRTCManager => WebRTCManager.to;

  final _activeRemoteTransfers = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get activeRemoteTransfers =>
      _activeRemoteTransfers;

  // Transfer list management
  static const _maxTransfers = 10;
  static const _completedTransferCleanupSeconds = 30;
  final Map<String, Timer> _transferCleanupTimers = {};

  // Social Nudge debounce - max 1 per device per 30 seconds
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};

  @override
  void onInit() {
    super.onInit();
    _initWebRTC();
  }

  void _initWebRTC() {
    _webRTCManager.onProgress = (progress) {
      if (_activeRemoteTransfers.isNotEmpty) {
        final transfer = _activeRemoteTransfers.last;
        transfer['progress'] = progress;
        transfer['status'] = progress >= 1.0 ? 'Completed' : 'Transferring...';
        _activeRemoteTransfers.refresh();

        // Schedule cleanup if completed
        if (progress >= 1.0) {
          final id = transfer['id'] as String?;
          if (id != null) {
            _scheduleTransferCleanup(id);
          }
        }
      }
    };

    _webRTCManager.onFileReceived = (path) {
      Get.snackbar('File Received', 'Saved to: $path',
          snackPosition: SnackPosition.BOTTOM);
    };

    _webRTCManager.onIncomingFileRequest = (fileName, deviceId, size) {
      _showAcceptDialog(fileName, deviceId, size);
    };
  }

  void _showAcceptDialog(String fileName, String senderId, int size) {
    Get.dialog(
      AlertDialog(
        title: const Text('Incoming File Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Device: $senderId'),
            const SizedBox(height: 8),
            Text('File: $fileName'),
            Text('Size: ${(size / 1024 / 1024).toStringAsFixed(2)} MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _webRTCManager.rejectIncomingTransfer();
              Get.back();
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              _webRTCManager.acceptIncomingTransfer();
              Get.back();
              Get.snackbar('Transfer Started', 'Downloading $fileName...');

              // Add to active transfers so progress is shown
              final transferId =
                  DateTime.now().millisecondsSinceEpoch.toString();
              final transfer = {
                'id': transferId,
                'fileName': fileName,
                // We assume 'Connecting...' or 'Downloading...' until onProgress updates it
                'status': 'Downloading...',
                'progress': 0.0,
                'isDownload': true,
              };
              _addTransfer(transfer);
            },
            child: const Text('Accept'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        Get.snackbar('Error', 'Device not registered with Firebase yet');
        return;
      }

      // 1. Pick File
      final result = await FilePicker.platform.pickFiles(
        withReadStream: kIsWeb,
      );
      if (result == null) return;

      final fileName = result.files.single.name;
      final size = result.files.single.size;

      Stream<List<int>> stream;
      if (kIsWeb) {
        stream = result.files.single.readStream!;
      } else {
        stream = File(result.files.single.path!).openRead();
      }

      // 2. Add to active transfers (with limit enforcement)
      final transferId = DateTime.now().millisecondsSinceEpoch.toString();
      final transfer = {
        'id': transferId,
        'fileName': fileName,
        'status': 'Connecting...',
        'progress': 0.0,
        'isDownload': false,
      };
      _addTransfer(transfer);

      // 3. Social Nudge (with debounce)
      await _sendSocialNudge(device.id, fileName);

      // 4. Start WebRTC Connection
      _activeRemoteTransfers.last['status'] = 'Connecting...';
      _activeRemoteTransfers.refresh();

      await _webRTCManager.startConnection(device.id);

      // Wait for connection to be ESTABLISHED
      await _webRTCManager.waitUntilConnected();

      _activeRemoteTransfers.last['status'] = 'Waiting for acceptance...';
      _activeRemoteTransfers.refresh();

      // 5. Send Data
      await _webRTCManager.sendData(stream, fileName, size);
      
    } catch (e) {
      Get.snackbar('Error', 'Remote transfer failed: $e',
          snackPosition: SnackPosition.BOTTOM);
      if (_activeRemoteTransfers.isNotEmpty) {
        _activeRemoteTransfers.last['status'] = 'Failed';
        _activeRemoteTransfers.refresh();
      }
    }
  }

  /// Sends Social Nudge with debounce (max 1 per device per 30 seconds).
  Future<void> _sendSocialNudge(String recipientId, String filename) async {
    // Check debounce
    final lastNudge = _lastNudgeTimes[recipientId];
    if (lastNudge != null) {
      final elapsed = DateTime.now().difference(lastNudge).inSeconds;
      if (elapsed < _nudgeDebounceSeconds) {
        Get.log(
            'Social nudge debounced for $recipientId (${_nudgeDebounceSeconds - elapsed}s remaining)');
        return;
      }
    }

    try {
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'recipientId': recipientId,
        'filename': filename,
      });
      _lastNudgeTimes[recipientId] = DateTime.now();
      Get.log('Social nudge sent to $recipientId');
    } catch (e) {
      Get.log('Social nudge failed: $e');
    }
  }

  /// Adds a transfer to the list, enforcing max limit.
  void _addTransfer(Map<String, dynamic> transfer) {
    while (_activeRemoteTransfers.length >= _maxTransfers) {
      final oldest = _activeRemoteTransfers.first;
      final id = oldest['id'] as String?;
      if (id != null) {
        _transferCleanupTimers[id]?.cancel();
        _transferCleanupTimers.remove(id);
      }
      _activeRemoteTransfers.removeAt(0);
    }
    _activeRemoteTransfers.add(transfer);
  }

  /// Schedules auto-removal of a completed transfer.
  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers[transferId]?.cancel();
    _transferCleanupTimers[transferId] = Timer(
      const Duration(seconds: _completedTransferCleanupSeconds),
      () {
        _activeRemoteTransfers.removeWhere((t) => t['id'] == transferId);
        _transferCleanupTimers.remove(transferId);
        Get.log('Auto-removed completed remote transfer: $transferId');
      },
    );
  }

  @override
  void onClose() {
    // Cancel all cleanup timers
    for (final timer in _transferCleanupTimers.values) {
      timer.cancel();
    }
    _transferCleanupTimers.clear();
    super.onClose();
  }
}
