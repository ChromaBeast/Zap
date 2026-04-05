part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerUtils on WebRTCManager {
  Future<void> prewarmConnectionResources({bool force = false}) {
    return _refreshTurnConfiguration(force: force);
  }

  /// Verifies if PeerConnection is supported on this platform by attempting
  /// to create and close a test connection.
  Future<bool> verifyPeerConnectionSupport() async {
    final cached = _peerConnectionSupportCache;
    if (cached != null) return cached;

    final existingProbe = _peerConnectionSupportProbe;
    if (existingProbe != null) return existingProbe;

    final probe = () async {
      try {
        await _refreshTurnConfiguration();
        final testPc = await createPeerConnection(_buildRtcConfiguration());
        await testPc.close();
        _peerConnectionSupportCache = true;
        return true;
      } catch (e) {
        Get.log('WebRTC: Platform does not support peer connections: $e');
        _peerConnectionSupportCache = false;
        return false;
      } finally {
        _peerConnectionSupportProbe = null;
      }
    }();
    _peerConnectionSupportProbe = probe;
    return probe;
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
