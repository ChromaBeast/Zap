import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class MyDeviceTile extends StatelessWidget {
  final DeviceModel device;

  const MyDeviceTile({
    super.key,
    required this.device,
  });

  IconData get _icon {
    switch (device.os) {
      case 'android':
        return Icons.phone_android;
      case 'ios':
        return Icons.phone_iphone;
      case 'windows':
        return Icons.laptop_windows;
      case 'macos':
        return Icons.laptop_mac;
      case 'web':
        return Icons.language;
      default:
        return Icons.devices;
    }
  }

  String get _lastSeen {
    final diff = DateTime.now().difference(device.lastSeen);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.1);
    final offlineDot = Theme.of(context).dividerColor;
    final automation = Zap.find<TransferAutomationService>();

    return AppSignalBuilder(
      () => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        leading: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_icon, color: AppTheme.primaryColor),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: device.isRecentlyActive ? Colors.green : offlineDot,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).cardColor,
                    width: 2,
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          device.name,
          style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
        ),
        subtitle: Text(
          '${device.os.capitalize ?? device.os} - Trusted receive ${automation.isTrustedDevice(device.id) ? 'on' : 'off'} - Last seen $_lastSeen',
          style: TextStyle(fontSize: 12, color: subtitleColor),
        ),
        trailing: SizedBox(
          width: 132,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Switch(
                value: automation.isTrustedDevice(device.id),
                thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                  WidgetState.selected: Icon(
                    Icons.verified_rounded,
                  ),
                  WidgetState.any: Icon(
                    Icons.close_rounded,
                  ),
                }),
                onChanged: (value) =>
                    automation.setTrustedDevice(device.id, value),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                color: AppTheme.errorColor,
                tooltip: 'Remove device',
                onPressed: () => _confirmRemove(context),
              ),
            ],
          ),
        ),
        isThreeLine: true,
        dense: false,
        minVerticalPadding: 10,
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final confirmed = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Remove device',
        contentText:
            'Are you sure you want to remove ${device.name}? You may need to sign in again on that device.',
        secondaryLabel: 'Cancel',
        onSecondary: () => Zap.back(result: false),
        primaryLabel: 'Remove',
        primaryFilled: false,
        primaryDestructive: true,
        onPrimary: () => Zap.back(result: true),
      ),
    );

    if (confirmed == true && Zap.isRegistered<DeviceService>()) {
      try {
        await Zap.find<DeviceService>().removeDeviceById(device.id);
        AppToast.success('Device removed');
      } catch (e) {
        ErrorFeedbackMapper.showToast(
          e,
          fallbackTitle: 'Failed to remove device',
          fallbackDetail: 'Please try again.',
        );
      }
    }
  }
}
