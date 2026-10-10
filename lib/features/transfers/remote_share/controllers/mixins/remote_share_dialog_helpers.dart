part of '../remote_share_workflow.dart';

Future<void> _showRemoteShareDeviceSelectionDialog(
  _RemoteShareDialogsMixin controller,
) async {
  if (controller.selectedFiles.isEmpty) {
    AppToast.info(AppCopy.text('uif96641ba'));
    return;
  }
  final discovery = Zap.find<OfflineNearbyService>();
  await Zap.dialog(
    AppConfirmDialog(
      titleText: AppCopy.text('ui79b86482'),
      content: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : Zap.height;
          return SizedBox(
            height: (available * 0.6).clamp(140.0, 360.0),
            width: double.maxFinite,
            child: AppSignalBuilder(() {
              final devices = controller._deviceService.myDevices;
              final peers = discovery.nearbyPeers;
              if (devices.isEmpty && peers.isEmpty) {
                return Center(
                  child: Text(AppCopy.text('uifd349395')),
                );
              }

              return ListView(
                children: [
                  if (devices.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                      child: Text(
                        AppCopy.text('ui17b9f9c'),
                        style: Zap.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final device in devices)
                      AppListTile(
                        leading: Stack(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  AppTokens.signalBlue.withValues(alpha: 0.10),
                              child: const Icon(Icons.devices,
                                  color: AppTokens.signalBlue),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: device.isOnline
                                      ? AppTokens.signalGreen
                                      : Zap.theme.dividerColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Zap.theme.cardColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        title: device.name,
                        subtitle: AppCopy.text('ui14c7dcec'),
                        onTap: () {
                          Zap.back();
                          controller.sendSelectedFilesToDevice(device);
                        },
                      ),
                  ],
                  if (peers.isNotEmpty) ...[
                    if (devices.isNotEmpty) const Divider(height: 24),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                      child: Text(
                        AppCopy.text('ui5808e843'),
                        style: Zap.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final peer in peers)
                      AppListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0x1A00B8A9),
                          child: Icon(
                            Icons.wifi_tethering_rounded,
                            color: Color(0xFF00B8A9),
                          ),
                        ),
                        title: peer.displayName,
                        subtitle: AppCopy.text(
                            'ui5f6451c1', [(peer.deviceId).toString()]),
                        onTap: () {
                          Zap.back();
                          controller.sendSelectedFilesToNearbyPeer(peer);
                        },
                      ),
                  ],
                ],
              );
            }),
          );
        },
      ),
      secondaryLabel: AppCopy.text('ui35afca3b'),
      onSecondary: () => Zap.back(),
    ),
  );
}
