part of '../notification_service.dart';

extension NotificationServicePermissions on NotificationService {
  Future<NotificationPermissionState> ensureNotificationPermission({
    bool prompt = true,
  }) async {
    final permissions = AppResources.find<PermissionService>();
    final currentState = await permissions.getNotificationPermissionState();
    if (currentState == NotificationPermissionState.notRequired ||
        currentState == NotificationPermissionState.granted) {
      return currentState;
    }
    if (!prompt) {
      return currentState;
    }

    final granted = await permissions.requestNotificationPermission();
    if (granted) {
      return NotificationPermissionState.granted;
    }
    return permissions.getNotificationPermissionState();
  }
}
