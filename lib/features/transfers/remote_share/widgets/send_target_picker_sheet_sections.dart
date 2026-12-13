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
                    : AppCopy.count(count, 'uiFileCountOne', 'uiFileCountMany');
                return _SheetTitleBlock(
                  title: AppCopy.text('ui7a1a59cc'),
                  subtitle: count == 0
                      ? AppCopy.text('ui792e2160')
                      : [
                          AppCopy.text('ui31d6d95d', [primaryName]),
                          // Say so before a friend is picked, not after.
                          if (summarizeSelectedFiles(controller.selectedFiles)
                              .exceedsFriendInternetLimit)
                            AppCopy.text('uiFriendInternetLimitNote', [
                              FileSizeFormatter.format(
                                  friendInternetSendLimitBytes)
                            ]),
                        ].join(' '),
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
          controller: _pickerQueryController,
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
final _pickerQueryController = TextEditingController();

class _PickerTargets extends StatefulWidget {
  const _PickerTargets({required this.controller, required this.discovery});

  final RemoteShareWorkflow controller;
  final OfflineNearbyService discovery;

  @override
  State<_PickerTargets> createState() => _PickerTargetsState();
}

class _PickerTargetsState extends State<_PickerTargets> {
  bool _showOffline = false;

  @override
  void initState() {
    super.initState();
    _pickerQuery.value = '';
    _pickerQueryController.clear();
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
      final mode = controller.sendMode.value;
      final devices = targetPrefs.sortDevices(
        controller.deviceService.myDevices
            .where((device) =>
                device.id != controller.deviceService.currentDeviceId &&
                device.isInstalledAppDevice)
            .toList(),
        ownerUid: currentUid,
      );
      // Same peers as Home: native discovery in Auto, and never this device
      // or a saved device twice.
      final peers = nearbyRecipientPeers(
        mode: mode,
        discovery: discovery,
        currentDeviceId: controller.deviceService.currentDeviceId,
        savedDeviceIds: devices.map((device) => device.id).toSet(),
      );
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
        return _PickerNoTargets(
          query: query.trim(),
          hasAnyone:
              devices.isNotEmpty || friends.isNotEmpty || peers.isNotEmpty,
          mode: mode,
          controller: controller,
        );
      }

      // Own devices that are offline fold, as on Home, unless a search is
      // looking for them or they are all there is.
      final searching = query.trim().isNotEmpty;
      final offline = [
        for (final device in filteredDevices)
          if (!searching && !device.isRecentlyActive) device
      ];
      final online = [
        for (final device in filteredDevices)
          if (searching || device.isRecentlyActive) device
      ];
      final folds = offline.isNotEmpty &&
          (online.isNotEmpty ||
              filteredPeers.isNotEmpty ||
              filteredFriends.isNotEmpty);
      return _PickerTargetSections(
        peers: filteredPeers,
        devices: folds ? online : filteredDevices,
        offlineDevices: folds ? offline : const [],
        showOffline: _showOffline,
        onToggleOffline: () => setState(() => _showOffline = !_showOffline),
        friends: filteredFriends,
        controller: controller,
      );
    });
  }
}

/// Footer "Change files" link. Scan QR lives in the Share menu only.
class _PickerFooter extends StatelessWidget {
  const _PickerFooter({required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppCopy.text('uic627bfbe'),
      icon: LucideIcons.file,
      variant: AppButtonVariant.ghost,
      fullWidth: true,
      onTap: () async {
        await controller.pickFilesForSend(
          replaceSelection: true,
          allowRecentSuggestions: false,
        );
      },
    );
  }
}

/// Shown when the search field filters every recipient out.
class _NoSearchMatches extends StatelessWidget {
  const _NoSearchMatches({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space24),
      child: Column(children: [
        Icon(LucideIcons.search_x,
            size: 32, color: AppTokens.mutedTextFor(context)),
        const SizedBox(height: AppTokens.space12),
        Text(
          AppCopy.text('uiPickerNoMatches', [query]),
          textAlign: TextAlign.center,
          style: AppTokens.titleMd.copyWith(color: AppTokens.textFor(context)),
        ),
        const SizedBox(height: AppTokens.space8),
        TextButton(
          onPressed: onClear,
          child: Text(AppCopy.text('ui5a13e946')),
        ),
      ]),
    );
  }
}

/// Shown when the picker has no target to list: either a search that matches
/// no one, or nobody found yet.
class _PickerNoTargets extends StatelessWidget {
  const _PickerNoTargets({
    required this.query,
    required this.hasAnyone,
    required this.mode,
    required this.controller,
  });

  final String query;
  final bool hasAnyone;
  final TransferSendMode mode;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    // A search that matches no one is not "still looking for devices".
    if (hasAnyone && query.isNotEmpty) {
      return SliverToBoxAdapter(
        child: _NoSearchMatches(
          query: query,
          onClear: () {
            _pickerQueryController.clear();
            _pickerQuery.value = '';
          },
        ),
      );
    }
    return SliverToBoxAdapter(
      child: DevicePickerEmptyCard(
        mode: mode,
        onUseRemote: () => controller.sendMode.value = TransferSendMode.remote,
      ),
    );
  }
}

/// Nearby peers, own devices, then friends, as on Home.
class _PickerTargetSections extends StatelessWidget {
  const _PickerTargetSections({
    required this.peers,
    required this.devices,
    required this.offlineDevices,
    required this.showOffline,
    required this.onToggleOffline,
    required this.friends,
    required this.controller,
  });

  final List<LocalNearbyPeer> peers;
  final List<DeviceModel> devices;

  /// Own devices folded under "Show offline devices".
  final List<DeviceModel> offlineDevices;
  final bool showOffline;
  final VoidCallback onToggleOffline;
  final List<Friend> friends;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        if (peers.isNotEmpty)
          _TargetGridSection(
            title: AppCopy.text('ui301a1bca'),
            childCount: peers.length,
            itemBuilder: (context, index) => _NearbyTargetGridItem(
              peer: peers[index],
              controller: controller,
            ),
          ),
        // Same order as Home: own devices before friends, so they are not
        // hidden below a long friends grid.
        if (devices.isNotEmpty || offlineDevices.isNotEmpty)
          _RemoteDeviceListSection(
            devices: [...devices, if (showOffline) ...offlineDevices],
            controller: controller,
            fold: offlineDevices.isEmpty
                ? null
                : OfflineDevicesFold(
                    count: offlineDevices.length,
                    expanded: showOffline,
                    onToggle: onToggleOffline,
                  ),
          ),
        if (friends.isNotEmpty)
          _TargetGridSection(
            title: AppCopy.text('ui63cc7b7a'),
            childCount: friends.length,
            itemBuilder: (context, index) => _FriendTargetGridItem(
              friend: friends[index],
              controller: controller,
            ),
          ),
      ],
    );
  }
}
