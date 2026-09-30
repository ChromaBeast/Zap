part of 'send_target_picker_sheet.dart';

class _FriendTargetGridItem extends StatelessWidget {
  const _FriendTargetGridItem({
    required this.friend,
    required this.controller,
  });

  final Friend friend;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: _FriendAvatar(friend: friend),
      label: _friendLabel(friend),
      subtitle: controller.sendMode.value == TransferSendMode.local
          ? 'Local connection needs discovery'
          : friend.isOnline.value
              ? 'Internet · Available'
              : 'Offline · Invite to connect',
      onTap: () => _sendToPickedTarget(
        controller,
        () => controller.sendFilesToFriendAndRemember(friend),
      ),
    );
  }
}

class _NearbyTargetGridItem extends StatelessWidget {
  const _NearbyTargetGridItem({
    required this.peer,
    required this.controller,
  });

  final OfflineNearbyPeer peer;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: const _NearbyAvatar(),
      label: peer.displayName,
      subtitle: 'Local connection available',
      onTap: () => _sendToPickedTarget(controller, () async {
        await controller.sendSelectedFilesToNearbyPeer(peer);
      }),
    );
  }
}
