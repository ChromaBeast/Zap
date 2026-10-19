import 'dart:io';

import 'package:get_storage/get_storage.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_client.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_copy.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/state/zap.dart';

Future<DesktopUpdateService?> configureDesktopUpdates() async {
  if (!Platform.isWindows) return null;
  final storage = GetStorage();
  final info = await PackageInfo.fromPlatform();
  final saved = storage.read<String>('desktop.updateMode');
  final mode =
      DesktopUpdateMode.values.where((v) => v.name == saved).firstOrNull ??
          DesktopUpdateMode.notify;
  final backend = DesktopUpdateClient(
    feed: Uri.parse(const String.fromEnvironment('WINDOWS_UPDATE_FEED',
        defaultValue:
            'https://github.com/ChromaBeast/Zap-releases/releases/latest/download/windows-update.json')),
    publicKey: const String.fromEnvironment('WINDOWS_UPDATE_PUBLIC_KEY'),
    launchInstaller: (path) async {
      final desktop = Zap.find<DesktopIntegrationService>();
      await Zap.maybeFind<TransferRecoveryService>()?.flush();
      await Zap.maybeFind<TransferHistoryMetadataService>()?.flush();
      await storage.save();
      // Inno Setup waits for this exact process to exit before replacing files.
      final installer = await Process.start(
          path,
          [
            '/VERYSILENT',
            '/SUPPRESSMSGBOXES',
            '/NORESTART',
            '/SP-',
            '/ZAPUPDATE=1',
            '/ZAPPID=$pid',
            '/DIR=${p.dirname(Platform.resolvedExecutable)}',
            '/LOG=${p.join(p.dirname(path), 'install.log')}',
          ],
          mode: ProcessStartMode.detached);
      try {
        await desktop.quit();
      } catch (_) {
        Process.killPid(installer.pid);
        rethrow;
      }
    },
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
            await Zap.find<DesktopIntegrationService>().show();
            Zap.toNamed(AppRoutes.settings);
          };
          notification.onClose = (_) => notification.destroy();
          await notification.show();
          await storage.write('desktop.notifiedUpdate', version);
        },
      ),
      permanent: true);
}
