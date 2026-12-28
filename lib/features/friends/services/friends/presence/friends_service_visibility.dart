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

  /// Applies the preference stored in Firestore, so a change made on another
  /// device converges here. Runs once per signed-in user; see
  /// [refreshOnlineStatusSharing] for later reads.
  Future<void> hydrateOnlineStatusSharing(String userId) async {
    if (_visibilityHydratedForUserId == userId) return;
    _visibilityHydratedForUserId = userId;
    if (!await _applyServerOnlineStatusSharing(userId) &&
        _visibilityHydratedForUserId == userId) {
      // Allow a later ensureListening() to retry.
      _visibilityHydratedForUserId = null;
    }
  }

  /// Reads the preference again before this device publishes presence, since
  /// the user may have gone hidden on another device meanwhile. Bounded, and
  /// keeps the current state when the server cannot be reached.
  Future<void> refreshOnlineStatusSharing({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    await _applyServerOnlineStatusSharing(userId)
        .timeout(timeout, onTimeout: () => false);
  }

  Future<bool> _applyServerOnlineStatusSharing(String userId) async {
    try {
      final preferences = await loadDiscoveryPreferences(fromServer: true);
      if (_auth.currentUser?.uid != userId) return false;
      await Zap.maybeFind<DeviceService>()
          ?.setShareOnlineStatus(preferences.shareOnlineStatus);
      return true;
    } catch (e) {
      Zap.log('FriendsService: online-status read failed: $e');
      return false;
    }
  }
}
