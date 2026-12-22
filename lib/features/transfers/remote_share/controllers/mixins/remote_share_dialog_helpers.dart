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
      content: _SelectionDialogBody(
        heightFactor: 0.6,
        maxHeight: 360,
        child: _DeviceSelectionList(
          controller: controller,
          discovery: discovery,
        ),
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

/// Sizes a selection list to a share of the dialog's available height.
class _SelectionDialogBody extends StatelessWidget {
  const _SelectionDialogBody({
    required this.heightFactor,
    required this.maxHeight,
    required this.child,
  });

  final double heightFactor;
  final double maxHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available =
            constraints.maxHeight.isFinite ? constraints.maxHeight : Zap.height;
        return SizedBox(
          height: (available * heightFactor).clamp(140.0, maxHeight),
          width: double.maxFinite,
          child: child,
        );
      },
    );
  }
}

/// Saved devices, then nearby peers, each tile sending the selected files.
class _DeviceSelectionList extends StatelessWidget {
  const _DeviceSelectionList({
    required this.controller,
    required this.discovery,
  });

  final _RemoteShareDialogsMixin controller;
  final OfflineNearbyService discovery;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final devices = controller._deviceService.myDevices;
      final peers = discovery.nearbyPeers;
      if (devices.isEmpty && peers.isEmpty) {
        return Center(child: Text(AppCopy.text('uifd349395')));
      }
      return ListView(
        children: [
          if (devices.isNotEmpty) ...[
            _SelectionSectionLabel(AppCopy.text('ui17b9f9c')),
            for (final device in devices)
              AppListTile(
                leading: _SelectionGlyph(
                  icon: LucideIcons.monitor_smartphone,
                  tint: AppTokens.signalBlue,
                  iconColor: AppTokens.accentFor(context),
                  online: device.isOnline,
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
            _SelectionSectionLabel(AppCopy.text('ui5808e843')),
            for (final peer in peers)
              AppListTile(
                leading: _SelectionGlyph(
                  icon: LucideIcons.radio_tower,
                  tint: AppTokens.tealSignal,
                  iconColor: AppTokens.isDark(context)
                      ? AppTokens.tealSignal
                      : AppTokens.nearbyStrong,
                ),
                title: peer.displayName,
                subtitle:
                    AppCopy.text('ui5f6451c1', [(peer.deviceId).toString()]),
                onTap: () {
                  Zap.back();
                  controller.sendSelectedFilesToNearbyPeer(peer);
                },
              ),
          ],
        ],
      );
    });
  }
}

/// Small caps heading above a group of selection tiles.
class _SelectionSectionLabel extends StatelessWidget {
  const _SelectionSectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Text(
        text,
        style: AppTokens.label.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: AppTokens.trackingCaps,
          color: AppTokens.mutedTextFor(context),
        ),
      ),
    );
  }
}

/// Tinted 40pt icon tile, with an online dot when [online] is given.
class _SelectionGlyph extends StatelessWidget {
  const _SelectionGlyph({
    required this.icon,
    required this.tint,
    required this.iconColor,
    this.online,
  });

  final IconData icon;
  final Color tint;
  final Color iconColor;
  final bool? online;

  @override
  Widget build(BuildContext context) {
    final online = this.online;
    final tile = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(icon, size: 20, color: iconColor),
    );
    if (online == null) return tile;
    return Stack(
      children: [
        tile,
        Positioned(
          right: 2,
          bottom: 2,
          child: _OnlineDot(
            color: online
                ? AppTokens.successFor(context)
                : AppTokens.subtleBorderFor(context),
            borderColor: AppTokens.elevatedSurfaceFor(context),
          ),
        ),
      ],
    );
  }
}

/// 10pt presence dot with a ring in the surface colour.
class _OnlineDot extends StatelessWidget {
  const _OnlineDot({required this.color, required this.borderColor});

  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
      ),
    );
  }
}
