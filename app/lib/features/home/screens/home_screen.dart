import 'dart:convert';
import 'package:nsd/nsd.dart' as nsd;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/device_service.dart';
import '../../../../core/models/device_model.dart';
import '../../auth/screens/login_screen.dart';
import '../../local_share/controllers/local_share_controller.dart';

class HomeScreen extends GetView<LocalShareController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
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
                Get.offAll(() => const LoginScreen());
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
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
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
        ),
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

  Widget _buildDashboard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;
        return SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 24 : 16),
          child: Obx(() {
            final services = controller.discoveredServices;

            Widget nearbyDevicesList = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nearby Devices',
                  style: (isWide
                          ? Theme.of(context).textTheme.headlineSmall
                          : Theme.of(context).textTheme.titleLarge)
                      ?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (services.isEmpty)
                  AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.radar,
                              size: 48,
                              color: AppTheme.textSecondary
                                  .withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text(
                            'Searching for nearby devices...',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (isWide)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 3,
                    ),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return _buildDeviceItem(context, service);
                    },
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _buildDeviceItem(context, services[index]);
                    },
                  ),
              ],
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: nearbyDevicesList),
                  const SizedBox(width: 24),
                  Expanded(flex: 1, child: _buildActiveTransfers(context)),
                ],
              );
            } else {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  nearbyDevicesList,
                  const SizedBox(height: 32),
                  _buildActiveTransfers(context),
                ],
              );
            }
          }),
        );
      },
    );
  }

  Widget _buildDeviceItem(BuildContext context, nsd.Service service) {
    final fileName = service.txt?['file'] != null
        ? utf8.decode(service.txt!['file']!)
        : null;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.devices, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name ?? 'Unknown Device',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  fileName != null ? 'Sharing: $fileName' : 'Online',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          if (fileName != null)
            IconButton(
              icon: const Icon(Icons.download_rounded,
                  color: AppTheme.primaryColor),
              onPressed: () => controller.downloadFile(service),
            ),
        ],
      ),
    );
  }

  Widget _buildActiveTransfers(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Active Transfers',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (!controller.isSharing) {
            return AppCard(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No active transfers',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            );
          }

          return AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.upload_file,
                          color: AppTheme.secondaryColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.sharedFileName ?? 'Unknown File',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ready for download...',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.stop_circle_outlined,
                          color: Colors.red),
                      onPressed: () => controller.stopSharing(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: 0.0, // Indeterminate or 0 for now
                  backgroundColor: Colors.grey.withValues(alpha: 0.1),
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          );
        }),
      ],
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
              return AppCard(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No other devices found.\nLog in on another device to see it here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              );
            }

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: devices.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildDeviceTile(context, devices[index]);
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDeviceTile(BuildContext context, DeviceModel device) {
    IconData icon;
    switch (device.os.toLowerCase()) {
      case 'android':
        icon = Icons.android;
        break;
      case 'ios':
        icon = Icons.phone_iphone;
        break;
      case 'windows':
        icon = Icons.window;
        break;
      case 'macos':
        icon = Icons.computer;
        break;
      default:
        icon = Icons.devices;
    }

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: device.isOnline
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: device.isOnline ? Colors.green : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  device.isOnline
                      ? 'Online'
                      : 'Last seen: ${_formatTime(device.lastSeen)}',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        device.isOnline ? Colors.green : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (device.isOnline)
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Send'),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
