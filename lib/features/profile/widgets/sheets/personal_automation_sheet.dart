import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/automation/transfer_automation_models.dart';
import 'package:unishare_app/core/services/sharing/transfer/automation/transfer_automation_service.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

class PersonalAutomationSheet extends StatelessWidget {
  const PersonalAutomationSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const PersonalAutomationSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final automation = Get.find<TransferAutomationService>();
    final deviceService = Get.find<DeviceService>();

    return ProfileSheetScaffold(
      title: 'Personal Automation',
      subtitle: 'Trusted-device rules, receive automation, and watch folders.',
      child: Obx(() {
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
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (rules.isEmpty)
              Text(
                'No automations yet. Install the starter rules or add a Windows watch folder.',
                style: Get.textTheme.bodyMedium?.copyWith(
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
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            if (queue.isEmpty)
              Text(
                'No queued automation transfers right now.',
                style: Get.textTheme.bodyMedium?.copyWith(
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

    final folderPath = await FilePicker.platform.getDirectoryPath(
      dialogTitle: 'Choose a folder to watch',
    );
    if (folderPath == null || folderPath.isEmpty) return;

    final selectedDevice = await Get.dialog(
      SimpleDialog(
        title: const Text('Send queued files to'),
        children: trustedDevices
            .map(
              (device) => SimpleDialogOption(
                onPressed: () => Get.back(result: device),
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

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.66),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonal(
            onPressed: onAction,
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.rule,
    required this.onToggle,
    required this.onDelete,
  });

  final AutomationRule rule;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rule.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${rule.type.name} • ${rule.fileCategory.name}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.64),
                      ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: rule.enabled,
            onChanged: onToggle,
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}
