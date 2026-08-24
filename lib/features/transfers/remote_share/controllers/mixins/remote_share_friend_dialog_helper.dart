part of '../remote_share_workflow.dart';

Future<void> _showRemoteShareFriendSelectionDialog(
  _RemoteShareDialogsMixin controller,
) async {
  if (controller.selectedFiles.isEmpty) {
    AppToast.info('Please select files to share first');
    return;
  }
  final friendsService = FriendsService.to;
  await friendsService.loadCachedFriends();
  friendsService.ensureListening();
  await Zap.dialog(
    AppConfirmDialog(
      titleText: 'Select friend',
      content: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : Zap.height;
          return SizedBox(
            height: (available * 0.55).clamp(140.0, 340.0),
            width: double.maxFinite,
            child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: AppSignalBuilder(() {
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
                    final rateWait = controller._requestService
                        .rateLimitRemaining(friend.friendUserId);
                    final isRateLimited = rateWait != null;
                    final statusLabel = isRateLimited
                        ? 'Rate limited (retry in '
                            '${controller._formatRateLimitWait(rateWait)})'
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
                              Zap.back();
                              controller.sendSelectedFilesToFriend(
                                friend.friendUserId,
                                name,
                              );
                            },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      );
        },
        ),
      secondaryLabel: 'Cancel',
      onSecondary: () => Zap.back(),
    ),
  );
}
