part of '../notification_service.dart';

extension NotificationServiceToken on NotificationService {
  /// Syncs FCM token to database only if it has changed.
  /// This reduces unnecessary Firebase writes on every app launch.
  void _syncTokenToDatabase(String token) {
    // Skip if token hasn't changed
    if (_cachedToken == token) {
      Zap.log('FCM: Token unchanged, skipping sync');
      return;
    }

    _cachedToken = token;

    if (Zap.isRegistered<DeviceService>()) {
      Zap.find<DeviceService>().updateFcmToken(token);
      Zap.log('FCM: Token synced to database');
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb) return null;
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      Zap.log('Skipping getToken on Desktop');
      return null;
    }
    final fcm = _fcm;
    if (fcm == null) return null;
    await _finishQueuedRevocation(fcm);
    // TODO: migrate to register()/onRegistered with the token-sending backend.
    // ignore: deprecated_member_use
    return await fcm.getToken();
  }

  Future<void> refreshToken() async {
    final token = await getToken();
    if (token != null) {
      _syncTokenToDatabase(token);
    }
  }

  Future<void> _finishQueuedRevocation(FirebaseMessaging fcm) async {
    const key = NotificationService._tokenRevocationKey;
    if (_storage.read<bool>(key) != true) return;
    try {
      // ignore: deprecated_member_use
      await fcm.deleteToken().timeout(const Duration(seconds: 5));
      await _storage.remove(key);
    } catch (e) {
      // Stays queued. Until then pushes for the old account are dropped here.
      Zap.log('FCM: queued token revocation failed: $e');
    }
  }

  /// Invalidates this device's push token with Firebase, so pushes to it fail
  /// even if the database still lists it. Returns false when that failed.
  Future<bool> revokeToken() async {
    final hasToken = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    final fcm = _fcm;
    if (!hasToken || fcm == null) return true;
    try {
      // ignore: deprecated_member_use
      await fcm.deleteToken();
      return true;
    } catch (e) {
      Zap.log('FCM: token revocation failed: $e');
      return false;
    }
  }

  /// Clears the FCM token from the device's database entry.
  /// Call this when user logs out to stop receiving notifications.
  Future<void> clearFcmToken() async {
    _cachedToken = null;

    if (Zap.isRegistered<DeviceService>()) {
      await Zap.find<DeviceService>().clearFcmToken();
      Zap.log('FCM: Token cleared from database');
    }
  }
}
