part of '../notification_service.dart';

extension NotificationServiceToken on NotificationService {
  /// Syncs FCM token to database only if it has changed.
  /// This reduces unnecessary Firebase writes on every app launch.
  void _syncTokenToDatabase(String token) {
    // Skip if token hasn't changed
    if (_cachedToken == token) {
      AppResources.log('FCM: Token unchanged, skipping sync');
      return;
    }

    _cachedToken = token;

    if (AppResources.isRegistered<DeviceService>()) {
      AppResources.find<DeviceService>().updateFcmToken(token);
      AppResources.log('FCM: Token synced to database');
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb) {
      // IMPORTANT: Need VAPID key for Web Push
      // Format: _fcm.getToken(vapidKey: "YOUR_VAPID_KEY");
      // Using a placeholder - user should update this in Firebase Console
      final fcm = _fcm;
      if (fcm == null) return null;
      try {
        return await fcm.getToken(
          vapidKey:
              "BPwQP0XC4jtvW-PZtjUk8fMiSU5M1dk-y30ddtgWi0Sg6FQ7J1kN36_HL6oVYugsOS7t2dt1oxo0tJKkbWCRMMY", // Placeholder
        );
      } catch (e) {
        AppResources.log('Web getToken failed: $e');
        return null;
      }
    }
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      AppResources.log('Skipping getToken on Desktop');
      return null;
    }
    final fcm = _fcm;
    if (fcm == null) return null;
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

    if (AppResources.isRegistered<DeviceService>()) {
      await AppResources.find<DeviceService>().clearFcmToken();
      AppResources.log('FCM: Token cleared from database');
    }
  }
}
