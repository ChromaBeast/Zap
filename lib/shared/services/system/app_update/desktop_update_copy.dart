import 'package:zap/l10n/app_copy.dart';
import 'desktop_update_service.dart';

/// Desktop updater copy. It reads the ARB catalog directly, so it works before
/// localization is mounted and in every language the app ships.
class DesktopUpdateCopy {
  static String get title => AppCopy.text('uiDesktopUpdateTitle');
  static String get preference => AppCopy.text('uiDesktopUpdatePreference');
  static String mode(DesktopUpdateMode mode) => switch (mode) {
        DesktopUpdateMode.manual => AppCopy.text('uiDesktopUpdateManual'),
        DesktopUpdateMode.notify => AppCopy.text('uiDesktopUpdateNotify'),
        DesktopUpdateMode.automatic => AppCopy.text('uiDesktopUpdateAutomatic'),
      };
  static String get check => AppCopy.text('uiDesktopUpdateCheck');
  static String get install => AppCopy.text('uiDesktopUpdateInstall');
  static String get cancel => AppCopy.text('uiDesktopUpdateCancel');
  static String get description => AppCopy.text('uiDesktopUpdateDescription');
  static String get manualDescription =>
      AppCopy.text('uiDesktopUpdateManualDescription');
  static String get unconfigured => AppCopy.text('uiDesktopUpdateUnconfigured');
  static String get availableTitle =>
      AppCopy.text('uiDesktopUpdateAvailableTitle');
  static String availableBody(String version) =>
      AppCopy.text('uiDesktopUpdateAvailableBody', [version]);
  static String status(DesktopUpdateService service) {
    final version = service.release?.version.toString() ?? '';
    return switch (service.status) {
      DesktopUpdateStatus.idle => AppCopy.text('uiDesktopUpdateIdle'),
      DesktopUpdateStatus.checking => AppCopy.text('uiDesktopUpdateChecking'),
      DesktopUpdateStatus.current => AppCopy.text('uiDesktopUpdateCurrent'),
      DesktopUpdateStatus.available =>
        AppCopy.text('uiDesktopUpdateVersionAvailable', [version]),
      DesktopUpdateStatus.downloading => AppCopy.text(
          'uiDesktopUpdateDownloading',
          ['${(service.progress * 100).round()}']),
      DesktopUpdateStatus.waiting => AppCopy.text('uiDesktopUpdateWaiting'),
      DesktopUpdateStatus.installing =>
        AppCopy.text('uiDesktopUpdateInstalling'),
      DesktopUpdateStatus.failed
          when service.error?.contains('read_only_installation') ?? false =>
        AppCopy.text('uiDesktopUpdateReadOnly'),
      DesktopUpdateStatus.failed => AppCopy.text('uiDesktopUpdateFailed'),
    };
  }
}
