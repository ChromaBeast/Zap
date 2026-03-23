part of '../remote_share_controller.dart';

Future<void> _showRemoteShareDeviceSelectionDialog(
  _RemoteShareDialogsMixin controller,
) async {
  if (controller.selectedFiles.isEmpty) {
    AppToast.info('Please select files to share first');
    return;
  }
  final discovery = Get.find<DiscoveryService>();
  await Get.dialog(
    AppConfirmDialog(
      titleText: 'Select Nearby Device',
      content: SizedBox(
        height: 360,
        width: double.maxFinite,
        child: Obx(() {
          final devices = controller._deviceService.myDevices;
          final peers = discovery.nearbyPeers;
          if (devices.isEmpty && peers.isEmpty) {
            return const Center(
              child: Text('No nearby devices are available right now'),
            );
          }

          return ListView(
            children: [
              if (devices.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: Text(
                    'My Devices',
                    style: Get.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                for (final device in devices)
                  ListTile(
                    leading: Stack(
                      children: [
                        const CircleAvatar(
                          backgroundColor: Color(0x1A135BEC),
                          child: Icon(Icons.devices, color: Colors.blue),
                        ),
                        Positioned(
                          right: 2,
                          bottom: 2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: device.isOnline
                                  ? Colors.green
                                  : Get.theme.dividerColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Get.theme.cardColor,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    title: Text(device.name),
                    subtitle: const Text('Signed in with your account'),
                    onTap: () {
                      Get.back();
                      controller.sendSelectedFilesToDevice(device);
                    },
                  ),
              ],
              if (peers.isNotEmpty) ...[
                if (devices.isNotEmpty) const Divider(height: 24),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: Text(
                    'Nearby on This Network',
                    style: Get.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                for (final peer in peers)
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1A00B8A9),
                      child: Icon(
                        Icons.wifi_tethering_rounded,
                        color: Color(0xFF00B8A9),
                      ),
                    ),
                    title: Text(peer.displayName),
                    subtitle: Text('Device ${peer.deviceId}'),
                    onTap: () {
                      Get.back();
                      controller.sendSelectedFilesToNearbyPeer(peer);
                    },
                  ),
              ],
            ],
          );
        }),
      ),
      secondaryLabel: 'Cancel',
      onSecondary: () => Get.back(),
    ),
  );
}
