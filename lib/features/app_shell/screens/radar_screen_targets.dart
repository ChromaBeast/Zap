part of 'radar_screen.dart';

enum _RadarTargetKind {
  device,
  friend,
  guest,
}

class _RadarTarget {
  const _RadarTarget._({
    required this.kind,
    required this.label,
    required this.subtitle,
    required this.peer,
    this.device,
    this.friend,
  });

  factory _RadarTarget.device({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
    required DeviceModel device,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.device,
      label: label,
      subtitle: subtitle,
      peer: peer,
      device: device,
    );
  }

  factory _RadarTarget.friend({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
    required Friend friend,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.friend,
      label: label,
      subtitle: subtitle,
      peer: peer,
      friend: friend,
    );
  }

  factory _RadarTarget.guest({
    required String label,
    required String subtitle,
    required LocalNearbyPeer peer,
  }) {
    return _RadarTarget._(
      kind: _RadarTargetKind.guest,
      label: label,
      subtitle: subtitle,
      peer: peer,
    );
  }

  final _RadarTargetKind kind;
  final String label;
  final String subtitle;
  final LocalNearbyPeer peer;
  final DeviceModel? device;
  final Friend? friend;
}

Color _radarAccent(_RadarTargetKind kind) {
  switch (kind) {
    case _RadarTargetKind.device:
      return const Color(0xFF135BEC);
    case _RadarTargetKind.friend:
      return const Color(0xFF2EAD62);
    case _RadarTargetKind.guest:
      return const Color(0xFF00A99D);
  }
}

IconData _deviceIcon(String os) {
  switch (os.toLowerCase()) {
    case 'android':
      return Icons.phone_android_rounded;
    case 'ios':
      return Icons.phone_iphone_rounded;
    case 'windows':
      return Icons.laptop_windows_rounded;
    case 'macos':
      return Icons.laptop_mac_rounded;
    case 'web':
      return Icons.language_rounded;
    default:
      return Icons.devices_other_rounded;
  }
}

String _friendLabel(Friend friend) {
  if (friend.friendDisplayName.trim().isNotEmpty) {
    return friend.friendDisplayName.trim();
  }
  final email = friend.friendEmail.trim();
  if (email.contains('@')) {
    return email.split('@').first;
  }
  return email.isNotEmpty ? email : 'Friend';
}
