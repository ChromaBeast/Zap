import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get_storage/get_storage.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_client.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_copy.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/system/desktop/macos_desktop_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'desktop_update_installers.dart';

Future<DesktopUpdateService?> configureDesktopUpdates() async {
  if (kIsWeb || (!Platform.isWindows && !Platform.isMacOS)) return null;
  if (Platform.isMacOS) {
    Zap.put(MacOSDesktopService(prepareToQuit: flushDesktopState),
            permanent: true)
        .initialize();
  }
  final storage = GetStorage();
  // Signing out erases the main storage. What this device has seen must
  // outlive that, or an older signed feed would be accepted again.
  await GetStorage.init('desktop_updates');
  final seen = GetStorage('desktop_updates');
  final info = await PackageInfo.fromPlatform();
  final saved = storage.read<String>('desktop.updateMode');
  final mode =
      DesktopUpdateMode.values.where((v) => v.name == saved).firstOrNull ??
          DesktopUpdateMode.automatic;
  final backend = DesktopUpdateClient(
    platform: Platform.isMacOS ? 'macos-universal' : 'windows-x64',
    feed: Uri.parse(Platform.isMacOS
        ? const String.fromEnvironment('MACOS_UPDATE_FEED',
            defaultValue:
                'https://github.com/ChromaBeast/Zap/releases/latest/download/macos-update.json')
        : const String.fromEnvironment('WINDOWS_UPDATE_FEED',
            defaultValue:
                'https://github.com/ChromaBeast/Zap/releases/latest/download/windows-update.json')),
    publicKey: Platform.isMacOS
        ? const String.fromEnvironment('MACOS_UPDATE_PUBLIC_KEY')
        : const String.fromEnvironment('WINDOWS_UPDATE_PUBLIC_KEY'),
    launchInstaller: launchDesktopInstaller,
    readNewestSeen: () => seen.read<String>('newestSeen'),
    saveNewestSeen: (version) => seen.write('newestSeen', version),
  );
  return Zap.put(
      DesktopUpdateService(
        backend: backend,
        installedVersion:
            AppVersion.parse('${info.version}+${info.buildNumber}'),
        initialMode: mode,
        saveMode: (value) => storage.write('desktop.updateMode', value.name),
        beginInstall: () {
          if (Zap.isRegistered<WebRTCManager>() &&
              Zap.find<WebRTCManager>().hasActiveTransfers) {
            return false;
          }
          return ForegroundServiceManager.tryBeginAppUpdate();
        },
        cancelInstall: ForegroundServiceManager.cancelAppUpdate,
        onAvailable: (release) async {
          final version = release.version.toString();
          if (storage.read<String>('desktop.notifiedUpdate') == version) return;
          await localNotifier.setup(
              appName: 'Zap', shortcutPolicy: ShortcutPolicy.requireCreate);
          final notification = LocalNotification(
            title: DesktopUpdateCopy.availableTitle,
            body: DesktopUpdateCopy.availableBody(version),
          );
          notification.onClick = () async {
            if (Platform.isMacOS) {
              await Zap.find<MacOSDesktopService>().show();
            } else {
              await Zap.find<DesktopIntegrationService>().show();
            }
            Zap.toNamed(AppRoutes.settings);
          };
          notification.onClose = (_) => notification.destroy();
          await notification.show();
          await storage.write('desktop.notifiedUpdate', version);
        },
      ),
      permanent: true);
}
