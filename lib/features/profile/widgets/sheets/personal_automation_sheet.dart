import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

part 'personal_automation_sheet_tiles.dart';

class PersonalAutomationSheet extends StatelessWidget {
  const PersonalAutomationSheet({super.key});

  static void show() {
    AppResources.bottomSheet(
      const PersonalAutomationSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final automation = AppResources.find<TransferAutomationService>();
    final deviceService = AppResources.find<DeviceService>();

    return ProfileSheetScaffold(
      title: 'Personal Automation',
      subtitle: 'Trusted-device rules, receive automation, and watch folders.',
      child: AppSignalBuilder(() {
        final rules = automation.rules;
        final queue = automation.queue;
        final devices = deviceService.myDevices;
        final trustedCount = devices
            .where((device) => automation.isTrustedDevice(device.id))
            .length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoCard(
              title: 'Trusted devices',
              subtitle:
                  '$trustedCount device(s) can auto-accept same-account transfers when rules allow it.',
              actionLabel: Platform.isWindows
                  ? 'Install starter rules'
                  : 'Starter rules (Windows)',
              onAction: Platform.isWindows
                  ? () async {
                      await automation.installStarterRules();
                      AppToast.success('Starter automations added');
                    }
                  : null,
            ),
            if (!kIsWeb && Platform.isWindows) ...[
              const SizedBox(height: 12),
              _InfoCard(
                title: 'Windows watch folder',
                subtitle:
                    'Queue files from a folder and send them automatically when a trusted device comes online.',
                actionLabel: 'Add watch folder',
                onAction: () => _createWatchFolderRule(
                  automation: automation,
                  devices: devices,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              'Rules',
              style: AppResources.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (rules.isEmpty)
              Text(
                'No automations yet. Install the starter rules or add a Windows watch folder.',
                style: AppResources.textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.64),
                ),
              )
            else
              ...rules.map(
                (rule) => _RuleTile(
                  rule: rule,
                  onToggle: (enabled) =>
                      automation.upsertRule(rule.copyWith(enabled: enabled)),
                  onDelete: () => automation.removeRule(rule.id),
                ),
              ),
            const SizedBox(height: 18),
            Text(
              'Queue',
              style: AppResources.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (queue.isEmpty)
              Text(
                'No queued automation transfers right now.',
                style: AppResources.textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.64),
                ),
              )
            else
              ...queue.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_send_rounded),
                  title: Text(item.filePath.split(RegExp(r'[\\/]')).last),
                  subtitle: Text('Waiting for device ${item.targetDeviceId}'),
                ),
              ),
          ],
        );
      }),
    );
  }

  Future<void> _createWatchFolderRule({
    required TransferAutomationService automation,
    required List<DeviceModel> devices,
  }) async {
    if (kIsWeb || !Platform.isWindows) return;
    final trustedDevices = devices
        .where((device) => automation.isTrustedDevice(device.id))
        .toList();
    if (trustedDevices.isEmpty) {
      AppToast.info(
        'Trust a device first',
        detail: 'Turn on trusted receive for one of your signed-in devices.',
      );
      return;
    }

    final folderPath = await FilePicker.getDirectoryPath(
      dialogTitle: 'Choose a folder to watch',
    );
    if (folderPath == null || folderPath.isEmpty) return;

    final selectedDevice = await AppResources.dialog(
      SimpleDialog(
        title: const Text('Send queued files to'),
        children: trustedDevices
            .map(
              (device) => SimpleDialogOption(
                onPressed: () => AppResources.back(result: device),
                child: Text(device.name),
              ),
            )
            .toList(growable: false),
      ),
    );
    if (selectedDevice == null) return;

    await automation.createWatchFolderRule(
      name: 'Watch ${folderPath.split(RegExp(r'[\\/]')).last}',
      watchFolderPath: folderPath,
      targetDeviceId: (selectedDevice as DeviceModel).id,
    );
    AppToast.success('Watch folder added');
  }
}
