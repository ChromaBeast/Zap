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
  /// account. Safe to call before Firebase is ready. Without a cached value
  /// the preference is unknown, and nothing is published until
  /// [setShareOnlineStatus] brings the Firestore one.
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
    // Never keep the previous account's value.
    shareOnlineStatus.value = cached ?? true;
    _visibilityKnownForUid = cached == null ? null : uid;
  }

  /// Applies [value] to the cache and to RTDB, so friends see the change
  /// immediately instead of on the next lifecycle event.
  Future<void> setShareOnlineStatus(bool value) async {
    final uid = _auth.currentUser?.uid;
    if (shareOnlineStatus.value == value && _visibilityKnownForUid == uid) {
      if (!value) {
        // Another device may have come online since; hide it again.
        await applyPresenceVisibility();
        await _hideOtherDevices();
      } else if (_presenceHeldBack) {
        await applyPresenceVisibility();
      }
      return;
    }
    shareOnlineStatus.value = value;
    _visibilityKnownForUid = uid;
    if (uid != null) {
      await _prefsStorage.write(_shareOnlineStatusKeyFor(uid), value);
    }
    await applyPresenceVisibility();
    if (!value) await _hideOtherDevices();
  }

  /// Rewrites the presence node to match the current preference.
  Future<void> applyPresenceVisibility() async {
    final user = _auth.currentUser;
    final deviceId = _currentDeviceId;
    if (user == null || deviceId == null) return;
    _presenceHeldBack = false;
    final online = publishesPresence && !_isAway;
    try {
      await _db.ref('presence/${user.uid}/$deviceId').update({
        'isOnline': online,
        // Friends can read this node: while hidden, never advance lastSeen,
        // or they could watch activity timestamps move.
        if (online) 'lastSeen': ServerValue.timestamp,
      });
    } catch (e) {
      Zap.log('DeviceService: applyPresenceVisibility failed: $e');
    }
  }

  /// Marks the user's other devices offline too: any one of them left online
  /// keeps the whole account online for friends.
  Future<void> _hideOtherDevices() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      final ref = _db.ref('presence/$uid');
      final devices = (await ref.get()).value;
      if (devices is! Map) return;
      final updates = <String, Object?>{
        for (final entry in devices.entries)
          if (entry.key != _currentDeviceId &&
              entry.value is Map &&
              (entry.value as Map)['isOnline'] == true)
            '${entry.key}/isOnline': false,
      };
      if (updates.isNotEmpty) await ref.update(updates);
    } catch (e) {
      Zap.log('DeviceService: hiding other devices failed: $e');
    }
  }
}
