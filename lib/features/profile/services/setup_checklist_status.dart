import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';

/// Which setup steps apply on this device and which are done.
///
/// The Setup checklist screen and its Settings row both read this, so the
/// row's "done/total" count always matches the steps the screen lists.
class SetupChecklistStatus {
  const SetupChecklistStatus({
    required this.storageGranted,
    required this.cameraGranted,
    required this.notificationsGranted,
    required this.nearbyBlocker,
    this.showsCamera = false,
    this.showsNearby = false,
    this.showsNotifications = false,
  });

  final bool storageGranted;
  final bool cameraGranted;
  final bool notificationsGranted;
  final NearbyBlocker nearbyBlocker;

  /// Steps other than storage appear only where the platform supports them.
  final bool showsCamera;
  final bool showsNearby;
  final bool showsNotifications;

  bool get nearbyReady => nearbyBlocker == NearbyBlocker.none;

  /// Number of steps the checklist screen shows on this device.
  int get total =>
      1 +
      (showsCamera ? 1 : 0) +
      (showsNearby ? 1 : 0) +
      (showsNotifications ? 1 : 0);

  /// Number of those steps that are complete.
  int get done =>
      (storageGranted ? 1 : 0) +
      (showsCamera && cameraGranted ? 1 : 0) +
      (showsNearby && nearbyReady ? 1 : 0) +
      (showsNotifications && notificationsGranted ? 1 : 0);

  static Future<SetupChecklistStatus> load(
    PermissionService permissions,
  ) async {
    final showsNearby = PlatformDetector.isAndroid;
    final notificationState = await permissions
        .getNotificationPermissionState();
    return SetupChecklistStatus(
      storageGranted: await permissions.isStoragePermissionGranted(),
      cameraGranted: await permissions.isCameraPermissionGranted(),
      notificationsGranted:
          notificationState == NotificationPermissionState.granted ||
          notificationState == NotificationPermissionState.notRequired,
      nearbyBlocker: showsNearby
          ? await const NearbyPermissions().check()
          : NearbyBlocker.none,
      showsCamera: CapabilityDetector.hasCameraSupport(),
      showsNearby: showsNearby,
      showsNotifications: CapabilityDetector.hasNotificationSupport(),
    );
  }
}
