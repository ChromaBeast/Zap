import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/device_model.dart';

class ScheduleTarget {
  const ScheduleTarget({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.targetUserId,
    this.targetDeviceId,
  });

  factory ScheduleTarget.device(DeviceModel device, String currentUid) {
    return ScheduleTarget(
      id: 'device:${device.id}',
      label: device.name,
      subtitle: 'My Device - ${device.os}',
      targetUserId: currentUid,
      targetDeviceId: device.id,
    );
  }

  factory ScheduleTarget.friend(Friend friend) {
    final label = friend.friendDisplayName.trim().isNotEmpty
        ? friend.friendDisplayName.trim()
        : friend.friendEmail;
    return ScheduleTarget(
      id: 'friend:${friend.friendUserId}',
      label: label,
      subtitle: friend.friendEmail,
      targetUserId: friend.friendUserId,
    );
  }

  final String id;
  final String label;
  final String subtitle;
  final String targetUserId;
  final String? targetDeviceId;
}

List<ScheduleTarget> scheduleTargets(RemoteShareWorkflow controller) {
  final currentUid = AppResources.find<AuthService>().currentUser?.uid ?? '';
  final devices = controller.deviceService.myDevices.map(
    (device) => ScheduleTarget.device(device, currentUid),
  );
  final friends = AppResources.isRegistered<FriendsService>()
      ? AppResources.find<FriendsService>().friends.map(ScheduleTarget.friend)
      : const Iterable<ScheduleTarget>.empty();
  return [...devices, ...friends];
}
