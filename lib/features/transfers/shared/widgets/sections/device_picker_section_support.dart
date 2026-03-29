part of 'device_picker_section.dart';

List<DeviceModel> _orderedDevices(
  List<DeviceModel> devices, {
  required String? ownerUid,
  required SendTargetPreferencesService targetPrefs,
}) {
  if (devices.isEmpty) return const [];
  final recentDevices = targetPrefs
      .resolveRecents(
        devices: devices,
        friends: const <Friend>[],
      )
      .where((item) => item.device != null)
      .map((item) => item.device!)
      .toList(growable: false);
  final recentIds = recentDevices.map((device) => device.id).toSet();
  final remaining = targetPrefs.sortDevices(
    devices.where((device) => !recentIds.contains(device.id)).toList(),
    ownerUid: ownerUid,
  );
  return [...recentDevices, ...remaining];
}

Future<void> _pickAndSendToFriend(
  RemoteShareController controller,
  Friend friend,
) async {
  final picked = await controller.pickFilesForSend(
    replaceSelection: true,
    allowRecentSuggestions: false,
  );
  if (!picked || controller.selectedFiles.isEmpty) {
    return;
  }
  await controller.sendFilesToFriendAndRemember(friend);
}
