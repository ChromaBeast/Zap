import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/shared/services/system/desktop/desktop_launch_selection.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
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

  Future<bool> _confirm(String title, String body, String action) async {
    final ctx = context();
    if (!ctx.mounted) return false;
    return await showDialog<bool>(
            context: ctx,
            builder: (dialogContext) => AlertDialog(
                  title: Text(title),
                  content: Text(body),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: Text(AppCopy.text('ui35afca3b'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: Text(action)),
                  ],
                )) ??
        false;
  }

  Future<void> _launch(List<String> paths) async {
    await service.show();
    final workflow = Zap.maybeFind<RemoteShareWorkflow>();
    if (workflow == null) {
      AppToast.error(AppCopy.text('uid36a45c0'));
      return;
    }
    final selection = await DesktopLaunchSelection.fromPaths(paths);
    final files = selection.files;
    if (selection.unreadable.isNotEmpty) {
      AppToast.info(AppCopy.text('ui71ab25f5'));
    }
    if (files.isEmpty) return;
    if (workflow.selectedFiles.isNotEmpty &&
        !await _confirm(AppCopy.text('ui521fb838'), AppCopy.text('uif18a56fc'),
            AppCopy.text('uie4d54f63'))) {
      return;
    }
    workflow.selectedFiles
      ..clear()
      ..addAll(files);
    await workflow.showSendTargetPicker(pickIfEmpty: false);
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
