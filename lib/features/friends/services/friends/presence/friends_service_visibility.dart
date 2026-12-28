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
    // A read that started earlier may still hold the previous choice.
    _visibilityRead++;
    _latestVisibilityRead = Future<bool>.value(true);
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
  /// the user may have gone hidden on another device meanwhile. Returns
  /// whether the server answered within [timeout]. A slower answer is still
  /// applied, unless a newer read or choice replaced it.
  Future<bool> refreshOnlineStatusSharing({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return false;
    final read = _applyServerOnlineStatusSharing(userId).then((applied) {
      // Let the next server-confirmed friend list try again.
      if (!applied && _visibilityHydratedForUserId == userId) {
        _visibilityHydratedForUserId = null;
      }
      return applied;
    });
    return read.timeout(timeout, onTimeout: () => false);
  }

  Future<bool> _applyServerOnlineStatusSharing(String userId) =>
      _latestVisibilityRead = _readOnlineStatusSharing(
        userId,
        ++_visibilityRead,
      );

  Future<bool> _readOnlineStatusSharing(String userId, int read) async {
    try {
      final preferences = await loadDiscoveryPreferences(fromServer: true);
      if (_auth.currentUser?.uid != userId) return false;
      if (read != _visibilityRead) return await _latestVisibilityRead;
      // Not awaited: the choice counts at once, while its presence writes
      // finish only when the Realtime Database is connected.
      unawaited(Zap.maybeFind<DeviceService>()
          ?.setShareOnlineStatus(preferences.shareOnlineStatus)
          .catchError((Object e) {
        Zap.log('FriendsService: could not apply online status: $e');
      }));
      return true;
    } catch (e) {
      Zap.log('FriendsService: online-status read failed: $e');
      if (read != _visibilityRead) return await _latestVisibilityRead;
      return false;
    }
  }
}
