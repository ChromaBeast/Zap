import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/app_shell/controllers/desktop_drop_handler.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/state/zap.dart';

class DesktopShellController {
  DesktopShellController(this.context, this.service);
  final BuildContext Function() context;
  final DesktopIntegrationService service;
  bool _quitting = false;

  void attach() {
    service.onLaunch = _launch;
    service.onQuit = _quit;
    service.onSettings = () => Zap.toNamed(AppRoutes.settings);
    unawaited(service.drainLaunches());
  }

  void dispose() {
    service.onLaunch = null;
    service.onQuit = null;
    service.onSettings = null;
  }

  late final DesktopDropHandler _drops = DesktopDropHandler(context);

  Future<bool> _confirm(String title, String body, String action) =>
      confirmDesktopDialog(context(), title, body, action);

  Future<void> _launch(List<String> paths) async {
    await service.show();
    await _drops.handle(paths);
  }

  Future<void> _quit() async {
    if (_quitting) return;
    _quitting = true;
    try {
      if (ForegroundServiceManager.isRunning &&
          !await _confirm(AppCopy.text('uic7d473a'), AppCopy.text('uiac87c7d'),
              AppCopy.text('uic7b3d356'))) {
        return;
      }
      // Transfer recovery records are persisted by the existing transfer flows.
      if (Zap.isRegistered<TransferRecoveryService>()) {
        await Zap.find<TransferRecoveryService>().flush();
      }
      if (Zap.isRegistered<TransferHistoryMetadataService>()) {
        await Zap.find<TransferHistoryMetadataService>().flush();
      }
      await GetStorage().save();
      await service.quit();
    } finally {
      _quitting = false;
    }
  }
}
