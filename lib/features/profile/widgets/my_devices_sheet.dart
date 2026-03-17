import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_confirm_dialog.dart';
import 'package:unishare_app/core/widgets/app_toast.dart';

/// Bottom sheet that shows all registered devices from [DeviceService].
class MyDevicesSheet extends StatelessWidget {
  const MyDevicesSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const MyDevicesSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final dividerColor = Theme.of(context).dividerColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'My Devices',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Other devices signed in to your account',
            style: TextStyle(fontSize: 13, color: subtitleColor),
          ),
          const SizedBox(height: 20),
          Obx(() {
            if (!Get.isRegistered<DeviceService>()) {
              return const _EmptyDevices();
            }
            final devices = Get.find<DeviceService>().myDevices;
            if (devices.isEmpty) return const _EmptyDevices();
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: devices.length,
              separatorBuilder: (_, __) =>
                  Divider(color: dividerColor, height: 1),
              itemBuilder: (_, i) => _DeviceTile(device: devices[i]),
            );
          }),
        ],
      ),
    );
  }
}

class _EmptyDevices extends StatelessWidget {
  const _EmptyDevices();

  @override
  Widget build(BuildContext context) {
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.devices_other, size: 48, color: subtitleColor),
            const SizedBox(height: 12),
            Text(
              'No other devices',
              style: TextStyle(color: subtitleColor, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final DeviceModel device;
  const _DeviceTile({required this.device});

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
    final offlineBg = AppTheme.primaryColor.withValues(alpha: 0.08);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(_icon, color: AppTheme.primaryColor),
      ),
      title: Text(
        device.name,
        style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
      ),
      subtitle: Text(
        device.os.capitalize ?? device.os,
        style: TextStyle(fontSize: 12, color: subtitleColor),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: device.isRecentlyActive
                      ? Colors.green.withValues(alpha: 0.15)
                      : offlineBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  device.isRecentlyActive ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color:
                        device.isRecentlyActive ? Colors.green : subtitleColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                color: AppTheme.errorColor,
                tooltip: 'Remove device',
                onPressed: () => _confirmRemove(context),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _lastSeen,
            style: TextStyle(fontSize: 11, color: subtitleColor),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final confirmed = await Get.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Remove device',
        contentText:
            'Are you sure you want to remove ${device.name}? You may need to sign in again on that device.',
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(result: false),
        primaryLabel: 'Remove',
        primaryFilled: false,
        primaryDestructive: true,
        onPrimary: () => Get.back(result: true),
      ),
    );

    if (confirmed == true && Get.isRegistered<DeviceService>()) {
      try {
        await Get.find<DeviceService>().removeDeviceById(device.id);
        AppToast.success('Device removed');
      } catch (e) {
        AppToast.error('Failed to remove device', detail: e.toString());
      }
    }
  }
}

