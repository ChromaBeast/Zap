part of '../remote_share_workflow.dart';

Future<void> _showRemoteShareFriendSelectionDialog(
  _RemoteShareDialogsMixin controller,
) async {
  if (controller.selectedFiles.isEmpty) {
    AppToast.info(AppCopy.text('uif96641ba'));
    return;
  }
  final friendsService = FriendsService.to;
  await friendsService.loadCachedFriends();
  friendsService.ensureListening();
  await Zap.dialog(
    AppConfirmDialog(
      titleText: AppCopy.text('uif5dcb0bb'),
      content: _SelectionDialogBody(
        heightFactor: 0.55,
        maxHeight: 340,
        child: AppSignalBuilder(() {
          final friends = friendsService.friends;
          if (friends.isEmpty) {
            return Center(child: Text(AppCopy.text('ui5c29b1fb')));
          }
          return ListView.builder(
            itemCount: friends.length,
            itemBuilder: (context, index) => _FriendSelectionTile(
              friend: friends[index],
              controller: controller,
            ),
          );
        }),
      ),
      secondaryLabel: AppCopy.text('ui35afca3b'),
      onSecondary: () => Zap.back(),
    ),
  );
}

/// One friend; disabled with a retry hint while requests are rate limited.
class _FriendSelectionTile extends StatelessWidget {
  const _FriendSelectionTile({required this.friend, required this.controller});

  final Friend friend;
  final _RemoteShareDialogsMixin controller;

  @override
  Widget build(BuildContext context) {
    final name = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    final rateWait =
        controller._requestService.rateLimitRemaining(friend.friendUserId);
    final isRateLimited = rateWait != null;
    final statusLabel = isRateLimited
        ? 'Rate limited (retry in '
            '${controller._formatRateLimitWait(rateWait)})'
        : null;
    final isOnline = friend.isOnline.value;
    return AppListTile(
      leading: CircleAvatar(
        backgroundColor: (isRateLimited ? Colors.redAccent : Colors.blue)
            .withValues(alpha: 0.1),
        child: Stack(
          children: [
            const Center(child: Icon(LucideIcons.user, color: Colors.blue)),
            Positioned(
              right: 2,
              bottom: 2,
              child: _OnlineDot(
                color: isOnline ? Colors.green : Theme.of(context).dividerColor,
                borderColor: Theme.of(context).cardColor,
              ),
            ),
          ],
        ),
      ),
      title: name,
      subtitle: statusLabel,
      onTap: isRateLimited
          ? null
          : () {
              Zap.back();
              controller.sendSelectedFilesToFriend(friend.friendUserId, name);
            },
    );
  }
}
