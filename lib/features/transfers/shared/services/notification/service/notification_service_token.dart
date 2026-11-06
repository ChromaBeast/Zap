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
