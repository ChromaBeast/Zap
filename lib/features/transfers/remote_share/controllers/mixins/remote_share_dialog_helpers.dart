part of '../remote_share_workflow.dart';

Future<void> _showRemoteShareDeviceSelectionDialog(
  _RemoteShareDialogsMixin controller,
) async {
  if (controller.selectedFiles.isEmpty) {
    AppToast.info('Please select files to share first');
    return;
  }
  final discovery = AppResources.find<OfflineNearbyService>();
  await AppResources.dialog(
    AppConfirmDialog(
      titleText: 'Select Nearby Device',
      content: SizedBox(
        height: 360,
        width: double.maxFinite,
        child: AppSignalBuilder(() {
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
                    style: AppResources.textTheme.labelLarge?.copyWith(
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
                                  : AppResources.theme.dividerColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppResources.theme.cardColor,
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
                      AppResources.back();
                      controller.sendSelectedFilesToDevice(device);
                    },
                  ),
              ],
              if (peers.isNotEmpty) ...[
                if (devices.isNotEmpty) const Divider(height: 24),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: Text(
                    'Local Nearby',
                    style: AppResources.textTheme.labelLarge?.copyWith(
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
                      AppResources.back();
                      controller.sendSelectedFilesToNearbyPeer(peer);
                    },
                  ),
              ],
            ],
          );
        }),
      ),
      secondaryLabel: 'Cancel',
      onSecondary: () => AppResources.back(),
    ),
  );
}
