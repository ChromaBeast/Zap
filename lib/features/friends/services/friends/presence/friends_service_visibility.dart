part of '../friends_service.dart';

/// Bridges the durable Firestore "share online status" preference to
/// [DeviceService], which owns the RTDB presence writes friends read.
///
/// Firestore is the source of truth so the setting follows the account across
/// devices; [DeviceService] keeps a local cache it can read synchronously at
/// cold start. See `device_service_visibility.dart`.
extension FriendsServiceVisibility on FriendsService {
  /// Whether presence is currently being published. Defaults to true when
  /// [DeviceService] is not registered yet.
  bool get shareOnlineStatus =>
      Zap.maybeFind<DeviceService>(logOnFailure: false)
          ?.shareOnlineStatus
          .value ??
      true;

  /// Persists the preference, then applies it to presence immediately.
  ///
  /// Firestore first: if that write fails the caller sees the error and the
  /// local state stays consistent with the server.
  Future<void> setOnlineStatusSharing(bool value) async {
    await updateOnlineStatusSharing(value);
    await Zap.maybeFind<DeviceService>()?.setShareOnlineStatus(value);
  }

  /// Pulls the preference from Firestore so a change made on another device
  /// converges here. Runs once per signed-in user.
  Future<void> hydrateOnlineStatusSharing(String userId) async {
    if (_visibilityHydratedForUserId == userId) return;
    _visibilityHydratedForUserId = userId;
    try {
      final preferences = await loadDiscoveryPreferences();
      await Zap.maybeFind<DeviceService>()
          ?.setShareOnlineStatus(preferences.shareOnlineStatus);
    } catch (e) {
      // Allow a later ensureListening() to retry.
      _visibilityHydratedForUserId = null;
      Zap.log('FriendsService: online-status hydration failed: $e');
    }
  }
}
