import 'dart:io';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/webrtc_manager.dart';
import '../../../core/services/webrtc_signaling_service.dart';
import '../../../core/models/device_model.dart';

class RemoteShareController extends GetxController {
  final AuthService _authService;
  WebRTCManager? _webRTCManager;

  RemoteShareController(
      {AuthService? authService, WebRTCManager? webRTCManager})
      : _authService = authService ?? Get.find<AuthService>() {
    _webRTCManager = webRTCManager;
  }

  final _activeRemoteTransfers = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get activeRemoteTransfers =>
      _activeRemoteTransfers;

  @override
  void onInit() {
    super.onInit();
    _initWebRTC();
  }

  void _initWebRTC() {
    // Use the injected manager if available
    if (_webRTCManager != null) return;

    final user = _authService.currentUser;
    if (user != null) {
      final signaling = WebRTCSignalingService(user.uid);
      _webRTCManager = WebRTCManager(signaling);
      _webRTCManager!.init();

      _webRTCManager!.onProgress = (progress) {
        // Update progress in the last added transfer for simplicity in this demo
        // In a real app, you'd track by transfer ID
        if (_activeRemoteTransfers.isNotEmpty) {
          final transfer = _activeRemoteTransfers.last;
          transfer['progress'] = progress;
          transfer['status'] =
              progress >= 1.0 ? 'Completed' : 'Transferring...';
          _activeRemoteTransfers.refresh();
        }
      };

      _webRTCManager!.onFileReceived = (path) {
        Get.snackbar('File Received', 'Saved to: $path',
            snackPosition: SnackPosition.BOTTOM);
      };
    }
  }

  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      // 1. Pick File
      final result = await FilePicker.platform.pickFiles();
      if (result == null || result.files.single.path == null) return;
      final file = File(result.files.single.path!);

      // 2. Add to active transfers
      final transfer = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'fileName': result.files.single.name,
        'status': 'Connecting...',
        'progress': 0.0,
        'isDownload': false,
      };
      _activeRemoteTransfers.add(transfer);

      // 3. Social Nudge (Optional: Wake up recipient via Cloud Function)
      // For this implementation, we'll try to connect directly as the reciever
      // is assumed to be listening if online.
      // To strictly follow the "Social Nudge" requirement:
      await _sendSocialNudge(device.id, result.files.single.name);

      // 4. Start WebRTC Connection
      if (_webRTCManager == null) {
        throw Exception('WebRTC Manager not initialized');
      }
      await _webRTCManager!.startConnection(device.id);

      // 5. Send File
      await _webRTCManager!.sendFile(file);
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
      Get.log('Social nudge failed (maybe function not deployed?): $e');
      // We continue anyway as the device might be already awake
    }
  }

  @override
  void onClose() {
    _webRTCManager?.dispose();
    super.onClose();
  }
}
