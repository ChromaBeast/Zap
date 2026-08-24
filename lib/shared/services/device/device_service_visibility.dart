part of 'device_service.dart';

/// Gates the public `presence/{uid}/{deviceId}` node on the user's
/// "share online status" preference, so a user can appear offline to friends
/// while still using the app normally.
///
/// The durable copy of this preference lives in Firestore and is owned by
/// `FriendsService`; the copy here is a [GetStorage] cache because
/// `_registerCurrentDevice` writes presence at auth time, before Firestore
/// could be read. Without a synchronously readable cache a hidden user would
/// flash online on every cold start.
///
/// Only the `presence/` node is gated. `users/{uid}/devices/{id}/isOnline` is
/// owner-read only, so the user's own device list stays accurate while hidden.
extension DeviceServiceVisibility on DeviceService {
  String _shareOnlineStatusKeyFor(String uid) =>
      '${DeviceService._shareOnlineStatusKey}.$uid';

  /// Loads the cached preference for [uid], defaulting to the signed-in
  /// account. Safe to call before Firebase is ready; an absent cache leaves
  /// the default (visible) in place.
  void hydrateOnlineStatusVisibility({String? uid}) {
    uid ??= _auth.currentUser?.uid;
    if (uid == null) return;
    final scopedKey = _shareOnlineStatusKeyFor(uid);
    var cached = _prefsStorage.read<bool>(scopedKey);
    if (cached == null) {
      // One-time upgrade path from the pre-account-scoped key: attribute it
      // to whoever is signing in now, re-scope it, and drop the shared key.
      final legacy =
          _prefsStorage.read<bool>(DeviceService._shareOnlineStatusKey);
      if (legacy != null) {
        cached = legacy;
        unawaited(_prefsStorage.write(scopedKey, legacy));
        unawaited(_prefsStorage.remove(DeviceService._shareOnlineStatusKey));
      }
    }
    if (cached != null) {
      shareOnlineStatus.value = cached;
    }
  }

  /// Applies [value] to the cache and to RTDB, so friends see the change
  /// immediately instead of on the next lifecycle event.
  Future<void> setShareOnlineStatus(bool value) async {
    if (shareOnlineStatus.value == value) return;
    shareOnlineStatus.value = value;
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      await _prefsStorage.write(_shareOnlineStatusKeyFor(uid), value);
    }
    await applyPresenceVisibility();
  }

  /// Rewrites the presence node to match the current preference.
  Future<void> applyPresenceVisibility() async {
    final user = _auth.currentUser;
    final deviceId = _currentDeviceId;
    if (user == null || deviceId == null) return;
    try {
      await _db.ref('presence/${user.uid}/$deviceId').update({
        'isOnline': shareOnlineStatus.value,
        // Friends can read this node: while hidden, never advance lastSeen,
        // or they could watch activity timestamps move.
        if (shareOnlineStatus.value) 'lastSeen': ServerValue.timestamp,
      });
    } catch (e) {
      Zap.log('DeviceService: applyPresenceVisibility failed: $e');
    }
  }
}
