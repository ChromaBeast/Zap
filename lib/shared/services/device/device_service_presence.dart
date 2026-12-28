part of 'device_service.dart';

extension DeviceServicePresence on DeviceService {
  /// Explicitly mark device online in RTDB (useful after app resume).
  ///
  /// With [visibilityConfirmed] false friends are told nothing yet: the choice
  /// on this device may be older than one made elsewhere. Presence follows
  /// once [DeviceServiceVisibility.setShareOnlineStatus] brings it.
  Future<void> goOnline({bool visibilityConfirmed = true}) async {
    _isAway = false;
    _presenceHeldBack = !visibilityConfirmed;
    final uid = _auth.currentUser?.uid;
    final deviceId = _currentDeviceId;
    if (uid == null || deviceId == null) return;
    await _db.ref('users/$uid/devices/$deviceId').update({
      'isOnline': true,
      'lastSeen': ServerValue.timestamp,
    });
    // The account may have changed, or the app gone away, while waiting.
    if (_presenceHeldBack || _isAway || _auth.currentUser?.uid != uid) return;
    // Friends read this node, so it follows the visibility preference rather
    // than the actual connection state, and lastSeen never advances while
    // hidden.
    await _db.ref('presence/$uid/$deviceId').update({
      'isOnline': publishesPresence,
      if (publishesPresence) 'lastSeen': ServerValue.timestamp,
    });
  }

  /// Explicitly mark device offline in RTDB.
  /// Called by AuthService.signOut() before the SDK disconnects cleanly,
  /// because onDisconnect only fires on connection loss, not clean close.
  Future<void> goOffline() async {
    _isAway = true;
    _presenceHeldBack = false;
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;
    await _db.ref('users/${user.uid}/devices/$_currentDeviceId').update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
    if (!_isAway || _auth.currentUser?.uid != user.uid) return;
    await _db.ref('presence/${user.uid}/$_currentDeviceId').update({
      'isOnline': false,
      // While hidden, leave lastSeen untouched so friends cannot observe it.
      if (publishesPresence) 'lastSeen': ServerValue.timestamp,
    });
  }

  Future<void> removeCurrentDevice() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;
    final deviceId = _currentDeviceId!;
    await removeDeviceById(deviceId);
  }

  Future<bool> removeDeviceById(
    String deviceId, {
    String? expectedUserId,
  }) async {
    final user = _auth.currentUser;
    if (user == null ||
        (expectedUserId != null && user.uid != expectedUserId)) {
      return false;
    }
    try {
      await _db.ref().update({
        'users/${user.uid}/devices/$deviceId': null,
        'presence/${user.uid}/$deviceId': null,
      });
      return true;
    } catch (e) {
      Zap.log('Error removing device entry: $e');
      return false;
    }
  }

  Future<void> updateFcmToken(String token) async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'fcmToken': token});
    Zap.log('FCM token updated in database');
  }

  /// Clears the FCM token from the current device's database entry.
  /// Call this when user logs out to stop receiving notifications.
  Future<void> clearFcmToken() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'fcmToken': null});
    Zap.log('FCM token cleared from database');
  }

  Future<void> updateSharingStatus(int port, String fileName) async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'sharingPort': port, 'sharedFileName': fileName});
  }

  Future<void> clearSharingStatus() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'sharingPort': null, 'sharedFileName': null});
  }

  Future<void> updateLanDirectStatus({
    required bool enabled,
    int? port,
    int version = 1,
    String? authKey,
  }) async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({
      'lanDirectEnabled': enabled,
      'lanDirectPort': enabled ? port : null,
      'lanDirectVersion': enabled ? version : null,
      'lanDirectKey': enabled ? authKey : null,
    });
  }

  Future<void> clearLanDirectStatus() async {
    await updateLanDirectStatus(enabled: false);
  }
}
