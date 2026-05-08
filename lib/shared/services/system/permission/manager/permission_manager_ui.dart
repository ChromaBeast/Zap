part of 'permission_manager.dart';

extension PermissionManagerUI on PermissionManager {
  /// Shows user guidance when a permission is denied.
  ///
  /// Requirements: 7.4
  void _showPermissionDeniedGuidance(String permissionName, String message) {
    AppToast.info(message, detail: '$permissionName permission denied');
  }

  /// Shows user guidance when a permission is permanently denied
  /// and provides option to open app settings.
  ///
  /// Requirements: 7.4
  void _showPermanentlyDeniedGuidance(String permissionName, String message) {
    AppToast.error(
      message,
      detail: '$permissionName required — tap Settings to enable',
    );
    // Also open settings so the user doesn't have to hunt for the button.
    openAppSettings();
  }

  /// Handles errors that occur during permission requests.
  ///
  /// Requirements: 7.4
  void _handlePermissionError(String permissionName, Object error) {
    AppToast.error(
      '$permissionName permission error',
      detail: error.toString(),
    );
    AppResources.log(
      'PermissionManager: Error requesting $permissionName permission: $error',
    );
  }
}
