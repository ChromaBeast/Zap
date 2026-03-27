import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/shared/widgets/feedback/app_loading.dart';
import 'package:unishare_app/shared/widgets/surfaces/section_header.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/widgets/devices/remote_device_item.dart';

/// Reusable widget for displaying user's devices section.
/// Uses its own Obx to minimize rebuilds.
class MyDevicesSection extends StatelessWidget {
  const MyDevicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    final remoteController = Get.find<RemoteShareController>();

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: SectionHeader(title: 'My Devices', icon: Icons.devices_other),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        Obx(() => _buildContent(context, deviceService, remoteController)),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    DeviceService deviceService,
    RemoteShareController remoteController,
  ) {
    final myDevices = deviceService.myDevices;

    if (deviceService.isLoading && myDevices.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: AppLoading(message: 'Syncing your devices...'),
        ),
      );
    }

    if (myDevices.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.devices,
                size: 48,
                color: Theme.of(context).dividerColor,
              ),
              const SizedBox(height: 16),
              Text(
                'No other devices logged in.\nLog in on another device to send files directly.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).disabledColor,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index.isOdd) {
            return const SizedBox(height: 12);
          }
          return RemoteDeviceItem(
            device: myDevices[index ~/ 2],
            onSend: () =>
                remoteController.sendFileToDevice(myDevices[index ~/ 2]),
          );
        },
        childCount: math.max(0, myDevices.length * 2 - 1),
      ),
    );
  }
}
