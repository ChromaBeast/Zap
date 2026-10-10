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
    return CircularTargetCard(
      target: DevicePickerTargets.friend(
        friend,
        mode: controller.sendMode.value,
        onTap: () => _sendToPickedTarget(
          controller,
          () => controller.sendFilesToFriendAndRemember(friend),
        ),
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
    return CircularTargetCard(
      target: DevicePickerTargets.nearby(
        peer,
        onTap: () => _sendToPickedTarget(controller, () async {
          await controller.sendSelectedFilesToNearbyPeer(peer);
        }),
      ),
    );
  }
}
