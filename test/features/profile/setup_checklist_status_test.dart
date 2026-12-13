import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/profile/services/setup_checklist_status.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';

SetupChecklistStatus _status({
  bool storage = false,
  bool camera = false,
  bool notifications = false,
  NearbyBlocker nearby = NearbyBlocker.none,
  bool showsCamera = false,
  bool showsNearby = false,
  bool showsNotifications = false,
}) =>
    SetupChecklistStatus(
      storageGranted: storage,
      cameraGranted: camera,
      notificationsGranted: notifications,
      nearbyBlocker: nearby,
      showsCamera: showsCamera,
      showsNearby: showsNearby,
      showsNotifications: showsNotifications,
    );

void main() {
  group('SetupChecklistStatus', () {
    test('counts only storage where no other step applies', () {
      final status = _status(storage: true, camera: true, notifications: true);
      expect(status.total, 1);
      expect(status.done, 1);
    });

    test('counts every step the screen shows on Android', () {
      final status = _status(
        storage: true,
        camera: false,
        notifications: true,
        nearby: NearbyBlocker.bluetoothOff,
        showsCamera: true,
        showsNearby: true,
        showsNotifications: true,
      );
      expect(status.total, 4);
      expect(status.done, 2);
    });

    test('is complete when every shown step is done', () {
      final status = _status(
        storage: true,
        camera: true,
        notifications: true,
        showsCamera: true,
        showsNotifications: true,
      );
      expect(status.done, status.total);
      expect(status.total, 3);
    });
  });
}
