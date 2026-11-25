part of 'send_target_picker_sheet.dart';

/// Title, close button, transfer mode and the search field.
class _PickerHeader extends StatefulWidget {
  const _PickerHeader({
    required this.controller,
    required this.showHandle,
    required this.onRetryDiscovery,
  });

  final RemoteShareWorkflow controller;
  final bool showHandle;
  final VoidCallback onRetryDiscovery;

  @override
  State<_PickerHeader> createState() => _PickerHeaderState();
}

class _PickerHeaderState extends State<_PickerHeader> {
  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHandle) const BottomSheetDragHandle(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppSignalBuilder(() {
                final count = controller.selectedFiles.length;
                final primaryName = count == 1
                    ? controller.selectedFiles.first.name
                    : '$count files';
                return _SheetTitleBlock(
                  title: AppCopy.text('ui7a1a59cc'),
                  subtitle: count == 0
                      ? AppCopy.text('ui792e2160')
                      : AppCopy.text('ui31d6d95d', [primaryName]),
                );
              }),
            ),
            const SizedBox(width: AppTokens.space12),
            AppIconButton(
              icon: LucideIcons.x,
              size: 44,
              tooltip: AppCopy.text('uicd86acc3'),
              onTap: Zap.back,
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space16),
        AppSignalBuilder(() => TransferModeSelector(
              mode: controller.sendMode.value,
              onRetryDiscovery: widget.onRetryDiscovery,
              onChanged: (value) => controller.sendMode.value = value,
            )),
        const SizedBox(height: AppTokens.space12),
        TextField(
          onChanged: (value) => _pickerQuery.value = value,
          decoration: InputDecoration(
            hintText: AppCopy.text('ui95bc003f'),
            prefixIcon: const Icon(LucideIcons.search, size: 20),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
      ],
    );
  }
}

/// Query shared between the header field and the target list. Reset each
/// time the picker opens.
final _pickerQuery = ''.signal;

class _PickerTargets extends StatefulWidget {
  const _PickerTargets({required this.controller, required this.discovery});

  final RemoteShareWorkflow controller;
  final OfflineNearbyService discovery;

  @override
  State<_PickerTargets> createState() => _PickerTargetsState();
}

class _PickerTargetsState extends State<_PickerTargets> {
  @override
  void initState() {
    super.initState();
    _pickerQuery.value = '';
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final discovery = widget.discovery;
    final friendsService = Zap.find<FriendsService>();
    final targetPrefs = Zap.find<SendTargetPreferencesService>();
    final currentUid = Zap.find<AuthService>().currentUser?.uid;
    return AppSignalBuilder(() {
      final query = _pickerQuery.value;
      final devices = targetPrefs.sortDevices(
        controller.deviceService.myDevices
            .where((device) =>
                device.id != controller.deviceService.currentDeviceId &&
                device.isInstalledAppDevice)
            .toList(),
        ownerUid: currentUid,
      );
      final peers = controller.sendMode.value == TransferSendMode.remote
          ? <OfflineNearbyPeer>[]
          : discovery.nearbyPeers.toList(growable: false);
      // A friend found on this network is listed once, under Nearby.
      final nearbyUids = peers.map((peer) => peer.uid).toSet();
      final friends = targetPrefs
          .sortFriends(friendsService.friends)
          .where((friend) => !nearbyUids.contains(friend.friendUserId))
          .toList(growable: false);
      final filteredDevices = _filterByQuery(devices,
          query: query, titleFor: (device) => '${device.name} ${device.os}');
      final filteredFriends = _filterByQuery(friends,
          query: query,
          titleFor: (friend) =>
              '${friend.friendDisplayName} ${friend.friendEmail}');
      final filteredPeers = _filterByQuery(peers,
          query: query, titleFor: (peer) => peer.displayName);

      if (filteredDevices.isEmpty &&
          filteredFriends.isEmpty &&
          filteredPeers.isEmpty) {
        return SliverToBoxAdapter(
            child: DevicePickerEmptyCard(mode: controller.sendMode.value));
      }

      return SliverMainAxisGroup(
        slivers: [
          if (filteredPeers.isNotEmpty)
            _TargetGridSection(
              title: AppCopy.text('ui301a1bca'),
              childCount: filteredPeers.length,
              itemBuilder: (context, index) => _NearbyTargetGridItem(
                peer: filteredPeers[index],
                controller: controller,
              ),
            ),
          // Same order as Home: own devices before friends, so they are not
          // hidden below a long friends grid.
          if (filteredDevices.isNotEmpty)
            _RemoteDeviceListSection(
              devices: filteredDevices,
              controller: controller,
            ),
          if (filteredFriends.isNotEmpty)
            _TargetGridSection(
              title: AppCopy.text('ui63cc7b7a'),
              childCount: filteredFriends.length,
              itemBuilder: (context, index) => _FriendTargetGridItem(
                friend: filteredFriends[index],
                controller: controller,
              ),
            ),
        ],
      );
    });
  }
}

/// Footer actions: optional "Change files" link and the Scan QR button.
class _PickerFooter extends StatelessWidget {
  const _PickerFooter({
    required this.controller,
    required this.allowChangeFiles,
  });

  final RemoteShareWorkflow controller;
  final bool allowChangeFiles;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (allowChangeFiles)
          Expanded(
            child: AppButton(
              label: AppCopy.text('uic627bfbe'),
              icon: LucideIcons.file,
              variant: AppButtonVariant.ghost,
              onTap: () async {
                await controller.pickFilesForSend(
                  replaceSelection: true,
                  allowRecentSuggestions: false,
                );
              },
            ),
          ),
        if (allowChangeFiles) const SizedBox(width: AppTokens.space12),
        Expanded(
          child: AppButton(
            label: AppCopy.text('ui334aaf1b'),
            icon: LucideIcons.scan_line,
            variant: AppButtonVariant.secondary,
            fullWidth: true,
            onTap: () {
              Zap.back();
              Zap.toNamed(AppRoutes.scanQr);
            },
          ),
        ),
      ],
    );
  }
}
