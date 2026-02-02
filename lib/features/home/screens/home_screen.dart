import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/nearby_device_item.dart';
import 'package:unishare_app/features/home/widgets/transfer_progress_item.dart';
import 'package:unishare_app/features/home/widgets/remote_device_item.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';

class HomeScreen extends GetView<LocalShareController> {
  const HomeScreen({super.key});

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildUnifiedDashboard(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.startSharingFile(),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.send_rounded, color: Colors.white),
        label:
            const Text('Broadcast File', style: TextStyle(color: Colors.white)),
        tooltip: 'Host a file for others to download',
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
          color: AppTheme.textSecondary,
          onPressed: () {
            Get.find<AuthService>().signOut();
            Get.offAllNamed(AppRoutes.login);
          },
        ),
      ],
    );
  }

  Widget _buildUnifiedDashboard(BuildContext context) {
    final deviceService = Get.find<DeviceService>();
    final remoteController = Get.find<RemoteShareController>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;

        return Obx(() {
          final activeTransfers = controller.activeTransfers;
          final activeRemoteTransfers = remoteController.activeRemoteTransfers;
          final nearbyDevices = controller.discoveredServices;
          final myDevices = deviceService.myDevices;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    // 1. Current Hosting Status
                    if (controller.isSharing) ...[
                      SliverToBoxAdapter(
                        child: _buildCurrentSharingStatus(context),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],

                    // 2. Active Transfers Section (Merged)
                    if (activeTransfers.isNotEmpty ||
                        activeRemoteTransfers.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: _buildSectionHeader(
                            context, 'Active Transfers', Icons.swap_horiz),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 16)),

                      // Local Transfers
                      if (activeTransfers.isNotEmpty)
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index.isOdd) {
                                return const SizedBox(height: 12);
                              }
                              return TransferProgressItem(
                                transfer: activeTransfers[index ~/ 2],
                              );
                            },
                            childCount: math.max(0, activeTransfers.length * 2 - 1),
                          ),
                        ),

                      if (activeTransfers.isNotEmpty &&
                          activeRemoteTransfers.isNotEmpty)
                        const SliverToBoxAdapter(child: SizedBox(height: 12)),

                      // Remote Transfers
                      if (activeRemoteTransfers.isNotEmpty)
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              if (index.isOdd) {
                                return const SizedBox(height: 12);
                              }
                              return TransferProgressItem(
                                transfer: activeRemoteTransfers[index ~/ 2],
                              );
                            },
                            childCount: math.max(0, activeRemoteTransfers.length * 2 - 1),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 32)),
                    ],

                    // 3. Nearby Shares (Downloadable)
                    SliverToBoxAdapter(
                      child: _buildSectionHeader(
                          context, 'Nearby Downloads', Icons.download_rounded),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    if (controller.isLoading && nearbyDevices.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: AppLoading(message: 'Searching for nearby files...'),
                        ),
                      )
                    else if (nearbyDevices.isEmpty)
                      SliverToBoxAdapter(
                        child: _buildEmptyState(
                            'No files being shared nearby.\nTap "Broadcast File" to share.',
                            Icons.radar),
                      )
                    else
                      SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 3 : 1,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 80,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => NearbyDeviceItem(
                            service: nearbyDevices[index],
                            onDownload: () =>
                                controller.downloadFile(nearbyDevices[index]),
                          ),
                          childCount: nearbyDevices.length,
                        ),
                      ),

                    const SliverToBoxAdapter(child: SizedBox(height: 32)),

                    // 4. My Devices (Direct Send)
                    SliverToBoxAdapter(
                      child: _buildSectionHeader(
                          context, 'My Devices', Icons.devices_other),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 16)),

                    if (deviceService.isLoading && myDevices.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: AppLoading(message: 'Syncing your devices...'),
                        ),
                      )
                    else if (myDevices.isEmpty)
                      SliverToBoxAdapter(
                        child: _buildEmptyState(
                            'No other devices logged in.\nLog in on another device to send files directly.',
                            Icons.devices),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            if (index.isOdd) {
                              return const SizedBox(height: 12);
                            }
                            return RemoteDeviceItem(
                              device: myDevices[index ~/ 2],
                              onSend: () => remoteController
                                  .sendFileToDevice(myDevices[index ~/ 2]),
                            );
                          },
                          childCount: math.max(0, myDevices.length * 2 - 1),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        });
      },
    );
  }

  Widget _buildCurrentSharingStatus(BuildContext context) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.share, color: AppTheme.primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Currently Sharing',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Obx(() => Text(
                        controller.sharedFileName ?? 'Unknown file',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )),
                ],
              ),
            ),
            IconButton(
              onPressed: () => controller.stopSharing(),
              icon: const Icon(Icons.stop_circle_outlined),
              color: Colors.red,
              tooltip: 'Stop Sharing',
            ),
          ],
        ),
      ),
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
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
