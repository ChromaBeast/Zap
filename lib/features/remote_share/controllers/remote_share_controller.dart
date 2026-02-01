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

  @override
  void onInit() {
    super.onInit();
    _initWebRTC();
  }

  void _initWebRTC() {
    // WebRTCManager is now a permanent service
    
    // Wait for device ID to be ready before initializing WebRTC
    if (_deviceService.currentDeviceId != null) {
      _webRTCManager.init(_deviceService.currentDeviceId!);
    } else {
      // Listen for when it becomes available
      ever(_deviceService.myDevices, (_) {
        if (_deviceService.currentDeviceId != null) {
          _webRTCManager.init(_deviceService.currentDeviceId!);
        }
      });
    }

    _webRTCManager.onProgress = (progress) {
      if (_activeRemoteTransfers.isNotEmpty) {
        final transfer = _activeRemoteTransfers.last;
        transfer['progress'] = progress;
        transfer['status'] = progress >= 1.0 ? 'Completed' : 'Transferring...';
        _activeRemoteTransfers.refresh();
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
              Get.back(); // Close dialog
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              _webRTCManager.acceptIncomingTransfer();
              Get.back(); // Close dialog
              Get.snackbar('Transfer Started', 'Downloading $fileName...');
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
        withReadStream: kIsWeb, // Required for web to stream large files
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

      // 2. Add to active transfers
      final transfer = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'fileName': fileName,
        'status': 'Connecting...',
        'progress': 0.0,
        'isDownload': false,
      };
      _activeRemoteTransfers.add(transfer);

      // 3. Social Nudge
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

  Future<void> _sendSocialNudge(String recipientId, String filename) async {
    try {
      final callable = FirebaseFunctions.instance.httpsCallable('SocialNudge');
      await callable.call({
        'senderId': _authService.currentUser?.uid,
        'recipientId': recipientId,
        'filename': filename,
      });
    } catch (e) {
      Get.log('Social nudge failed: $e');
    }
  }

  @override
  void onClose() {
    _webRTCManager.dispose();
    super.onClose();
  }
}
