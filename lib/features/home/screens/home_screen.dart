import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/device_service.dart';
import '../../local_share/controllers/local_share_controller.dart';
import '../../remote_share/controllers/remote_share_controller.dart';
import '../widgets/nearby_device_item.dart';
import '../widgets/transfer_progress_item.dart';
import '../widgets/remote_device_item.dart';

class HomeScreen extends GetView<LocalShareController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: TabBarView(
          children: [
            _buildDashboard(context),
            _buildRemoteShare(context),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => controller.startSharingFile(),
          backgroundColor: AppTheme.primaryColor,
          icon: const Icon(Icons.send_rounded, color: Colors.white),
          label: const Text('Send File', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text(
        'UniShare',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          color: AppTheme.textPrimary,
          onPressed: () {
            Get.find<AuthService>().signOut();
            Get.offAllNamed(AppRoutes.login);
          },
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          child: TabBar(
            indicator: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: Colors.white,
            unselectedLabelColor: AppTheme.textSecondary,
            labelStyle: const TextStyle(fontWeight: FontWeight.w600),
            tabs: const [
              Tab(text: 'Local Share'),
              Tab(text: 'Remote Share'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Obx(() {
            final activeTransfers = controller.activeTransfers;
            final nearbyDevices = controller.discoveredServices;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader(
                    context, 'Nearby Devices', Icons.wifi_tethering),
                const SizedBox(height: 16),
                if (nearbyDevices.isEmpty)
                  _buildEmptyState(
                      'Scanning for nearby devices...', Icons.radar)
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 3 : 1,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 80,
                    ),
                    itemCount: nearbyDevices.length,
                    itemBuilder: (context, index) => NearbyDeviceItem(
                      service: nearbyDevices[index],
                      onDownload: () =>
                          controller.downloadFile(nearbyDevices[index]),
                    ),
                  ),
                const SizedBox(height: 32),
                _buildSectionHeader(
                    context, 'Active Transfers', Icons.swap_horiz),
                const SizedBox(height: 16),
                if (activeTransfers.isEmpty)
                  _buildEmptyState(
                      'No active transfers', Icons.swap_horiz_outlined)
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: activeTransfers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => TransferProgressItem(
                      transfer: activeTransfers[index],
                    ),
                  ),
              ],
            );
          }),
        );
      },
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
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
            Icon(icon,
                size: 48, color: AppTheme.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoteShare(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Devices',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final devices = deviceService.myDevices;
            if (devices.isEmpty) {
              return _buildEmptyState(
                  'No other devices found.\nLog in on another device to see it here.',
                  Icons.devices_other);
            }

            final remoteTransfers =
                Get.find<RemoteShareController>().activeRemoteTransfers;

            return Column(
              children: [
                if (remoteTransfers.isNotEmpty) ...[
                  _buildSectionHeader(
                      context, 'Active Remote Transfers', Icons.cloud_sync),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: remoteTransfers.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => TransferProgressItem(
                      transfer: remoteTransfers[index],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: devices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => RemoteDeviceItem(
                    device: devices[index],
                    onSend: () => Get.find<RemoteShareController>()
                        .sendFileToDevice(devices[index]),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}
