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
  Future<Directory> getDownloadDirectory() async {
    Directory? downloadDir;
    try {
      if (Platform.isAndroid) {
        downloadDir = Directory('/storage/emulated/0/Download/UniShare');
      } else if (Platform.isIOS) {
        downloadDir = await getApplicationDocumentsDirectory();
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        downloadDir = await getDownloadsDirectory();
        downloadDir ??= await getApplicationDocumentsDirectory();
        downloadDir = Directory('${downloadDir.path}/UniShare');
      }
    } catch (e) {
      Get.log('Error getting downloads directory: $e');
      downloadDir = await getApplicationDocumentsDirectory();
    }

    final dir = await getApplicationDocumentsDirectory();
    final finalDir = downloadDir ?? dir;

    if (!await finalDir.exists()) {
      await finalDir.create(recursive: true);
    }
    return finalDir;
  }
}
