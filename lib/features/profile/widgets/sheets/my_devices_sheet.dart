import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/profile/widgets/sheets/my_device_tile.dart';

/// Bottom sheet that shows all registered devices from [DeviceService].
class MyDevicesSheet extends StatelessWidget {
  const MyDevicesSheet({super.key});

  static void show() {
    AppResources.bottomSheet(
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
          AppSignalBuilder(() {
            if (!AppResources.isRegistered<DeviceService>()) {
              return const _EmptyDevices();
            }
            final devices = AppResources.find<DeviceService>().myDevices;
            if (devices.isEmpty) return const _EmptyDevices();
            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: devices.length,
              separatorBuilder: (_, __) =>
                  Divider(color: dividerColor, height: 1),
              itemBuilder: (_, i) => MyDeviceTile(device: devices[i]),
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
