import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:path/path.dart' as p;
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/system/desktop/macos_desktop_service.dart';
import 'package:zap/shared/state/zap.dart';

Future<void> flushDesktopState() async {
  await Zap.maybeFind<TransferRecoveryService>(logOnFailure: false)?.flush();
  await Zap.maybeFind<TransferHistoryMetadataService>(logOnFailure: false)
      ?.flush();
  await GetStorage().save();
}

Future<void> launchDesktopInstaller(String path) async {
  if (Platform.isMacOS) {
    await Zap.find<MacOSDesktopService>().installUpdate(path);
    return;
  }
  final desktop = Zap.find<DesktopIntegrationService>();
  await flushDesktopState();
  // Inno Setup waits for this process to exit before replacing files.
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
}
