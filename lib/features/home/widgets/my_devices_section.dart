import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/remote_device_item.dart';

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
          child: _buildSectionHeader(context, 'My Devices', Icons.devices_other),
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
        child: _buildEmptyState(
          'No other devices logged in.\nLog in on another device to send files directly.',
          Icons.devices,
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
            onSend: () => remoteController.sendFileToDevice(myDevices[index ~/ 2]),
          );
        },
        childCount: math.max(0, myDevices.length * 2 - 1),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 48, color: AppTheme.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
