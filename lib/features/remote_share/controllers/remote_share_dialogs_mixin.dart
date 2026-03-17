part of 'remote_share_controller.dart';

mixin _RemoteShareDialogsMixin on _RemoteShareStateMixin {
  Future<void> showDeviceSelectionDialog() async {
    if (selectedFiles.isEmpty) {
      AppToast.info('Please select files to share first');
      return;
    }
    await Get.dialog(
      AppConfirmDialog(
        titleText: 'Select Device',
        content: SizedBox(
          height: 300,
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Obx(() {
                  final devices = _deviceService.myDevices;
                  if (devices.isEmpty) {
                    return const Center(child: Text('No devices found'));
                  }
                  return ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      final device = devices[index];
                      final isOnline = device.isOnline;
                      return ListTile(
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
                                  color: isOnline
                                      ? Colors.green
                                      : Theme.of(context).dividerColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Theme.of(context).cardColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        title: Text(device.name),
                        onTap: () {
                          Get.back();
                          sendSelectedFilesToDevice(device);
                        },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(),
      ),
    );
    _friendsService.stopListening();
  }

  Future<void> showFriendSelectionDialog() async {
    if (selectedFiles.isEmpty) {
      AppToast.info('Please select files to share first');
      return;
    }
    final friendsService = FriendsService.to;
    await friendsService.loadCachedFriends();
    friendsService.ensureListening();
    Get.dialog(
      AppConfirmDialog(
        titleText: 'Select Friend',
        content: SizedBox(
          height: 300,
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: Obx(() {
                  final friends = friendsService.friends;
                  if (friends.isEmpty) {
                    return const Center(child: Text('No friends found'));
                  }
                  return ListView.builder(
                    itemCount: friends.length,
                    itemBuilder: (context, index) {
                      final friend = friends[index];
                      final name = friend.friendDisplayName.isNotEmpty
                          ? friend.friendDisplayName
                          : friend.friendEmail;
                      final rateWait = _requestService
                          .rateLimitRemaining(friend.friendUserId);
                      final isRateLimited = rateWait != null;
                      final statusLabel = isRateLimited
                          ? 'Rate limited (retry in '
                              '${_formatRateLimitWait(rateWait)})'
                          : null;
                      final isOnline = friend.isOnline.value;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              (isRateLimited ? Colors.redAccent : Colors.blue)
                                  .withValues(alpha: 0.1),
                          child: Stack(
                            children: [
                              const Center(
                                child: Icon(Icons.person, color: Colors.blue),
                              ),
                              Positioned(
                                right: 2,
                                bottom: 2,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: isOnline
                                        ? Colors.green
                                        : Theme.of(context).dividerColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Theme.of(context).cardColor,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        title: Text(name),
                        subtitle: statusLabel == null
                            ? null
                            : Text(
                                statusLabel,
                                style: const TextStyle(color: Colors.redAccent),
                              ),
                        onTap: isRateLimited
                            ? null
                            : () {
                                Get.back();
                                sendSelectedFilesToFriend(
                                    friend.friendUserId, name);
                              },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(),
      ),
    );
  }

  void onFilesShared(List<dynamic> files) {
    if (files.isEmpty) return;
    final count = files.length;
    final firstName =
        (files.first.path as String).split(Platform.pathSeparator).last;
    final title = count > 1 ? '$count files' : firstName;
    Get.dialog(
      AppConfirmDialog(
        titleText: 'Share File',
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sharing: $title'),
            const SizedBox(height: 16),
            const Text('Select a device to send to:'),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              width: double.maxFinite,
              child: Obx(() {
                final devices = _deviceService.myDevices;
                if (devices.isEmpty) {
                  return const Center(child: Text('No devices found'));
                }
                return ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    final isOnline = device.isOnline;
                    return ListTile(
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
                                color: isOnline
                                    ? Colors.green
                                    : Theme.of(context).dividerColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).cardColor,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      title: Text(device.name),
                      onTap: () async {
                        Get.back();
                        for (final file in files) {
                          final path = file.path as String;
                          final name =
                              path.split(Platform.pathSeparator).last;
                          final size = await File(path).length();
                          await _initiateTransfer(
                            PlatformFile(name: name, size: size, path: path),
                            device,
                          );
                        }
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(),
      ),
    );
  }
}
