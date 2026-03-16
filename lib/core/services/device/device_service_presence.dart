part of 'device_service.dart';

extension DeviceServicePresence on DeviceService {
  /// Explicitly mark device offline in RTDB.
  /// Called by AuthService.signOut() before the SDK disconnects cleanly,
  /// because onDisconnect only fires on connection loss, not clean close.
  Future<void> goOffline() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;
    await _db.ref('users/${user.uid}/devices/$_currentDeviceId').update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
    await _db.ref('presence/${user.uid}/$_currentDeviceId').update({
      'isOnline': false,
      'lastSeen': ServerValue.timestamp,
    });
  }

  Future<void> removeCurrentDevice() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;
    final deviceId = _currentDeviceId!;
    try {
      await _db.ref('users/${user.uid}/devices/$deviceId').remove();
    } catch (e) {
      Get.log('Error removing device entry: $e');
    }
    try {
      await _db.ref('presence/${user.uid}/$deviceId').remove();
    } catch (e) {
      Get.log('Error removing presence entry: $e');
    }
  }

  Future<void> updateFcmToken(String token) async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'fcmToken': token});
    Get.log('FCM token updated in database');
  }

  /// Clears the FCM token from the current device's database entry.
  /// Call this when user logs out to stop receiving notifications.
  Future<void> clearFcmToken() async {
    final user = _auth.currentUser;
    if (user == null || _currentDeviceId == null) return;

    await _db
        .ref('users/${user.uid}/devices/$_currentDeviceId/private')
        .update({'fcmToken': null});
    Get.log('FCM token cleared from database');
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
}
