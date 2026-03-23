part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerUtils on WebRTCManager {
  /// Verifies if PeerConnection is supported on this platform by attempting
  /// to create and close a test connection.
  Future<bool> verifyPeerConnectionSupport() async {
    try {
      final testPc = await createPeerConnection(_config);
      await testPc.close();
      return true;
    } catch (e) {
      Get.log('WebRTC: Platform does not support peer connections: $e');
      return false;
    }
  }

  /// Checks if network permissions are required on this platform.
  bool requiresNetworkPermissions() {
    if (kIsWeb) return false;
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) return false;
    if (Platform.isWindows) return true;
    return false;
  }

  /// Gets the platform-specific download directory for UniShare.
  Future<Directory> getDownloadDirectory() => getUniShareDownloadDirectory();
}
