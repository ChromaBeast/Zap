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
                        style: AppTokens.label.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: AppTokens.trackingCaps,
                          color: AppTokens.mutedTextFor(context),
                        ),
                      ),
                    ),
                    for (final device in devices)
                      AppListTile(
                        leading: Stack(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppTokens.signalBlue
                                    .withValues(alpha: 0.12),
                                borderRadius:
                                    BorderRadius.circular(AppTokens.r12),
                              ),
                              child: Icon(Icons.devices,
                                  size: 20,
                                  color: AppTokens.accentFor(context)),
                            ),
                            Positioned(
                              right: 2,
                              bottom: 2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: device.isOnline
                                      ? AppTokens.successFor(context)
                                      : AppTokens.subtleBorderFor(context),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        AppTokens.elevatedSurfaceFor(context),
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
                        style: AppTokens.label.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: AppTokens.trackingCaps,
                          color: AppTokens.mutedTextFor(context),
                        ),
                      ),
                    ),
                    for (final peer in peers)
                      AppListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTokens.tealSignal.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppTokens.r12),
                          ),
                          child: Icon(
                            Icons.wifi_tethering_rounded,
                            size: 20,
                            color: AppTokens.isDark(context)
                                ? AppTokens.tealSignal
                                : AppTokens.nearbyStrong,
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

mixin _RemoteShareDialogsMixin
    on _RemoteShareStateMixin, _RemoteSharePickerMixin {
  Future<void> showDeviceSelectionDialog() {
    return _showRemoteShareDeviceSelectionDialog(this);
  }

  Future<void> showFriendSelectionDialog() {
    return _showRemoteShareFriendSelectionDialog(this);
  }
}
