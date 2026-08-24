part of 'send_target_picker_sheet.dart';

const _onlineFriendColor = AppTokens.signalGreen;
const _nearbyColor = AppTokens.tealSignal;

class _DeviceAvatar extends StatelessWidget {
  const _DeviceAvatar({required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = device.isRecentlyActive;
    final accent = _deviceAccent(device.os);

    return CircleAvatar(
      radius: 28,
      backgroundColor: isOnline
          ? accent.withValues(alpha: 0.14)
          : theme.colorScheme.surfaceContainerHighest,
      child: Icon(
        _deviceIcon(device.os),
        size: 28,
        color: isOnline
            ? accent
            : theme.colorScheme.onSurface.withValues(alpha: 0.36),
      ),
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOnline = friend.isOnline.value;

    return CircleAvatar(
      radius: 28,
      backgroundColor: isOnline
          ? _onlineFriendColor.withValues(alpha: 0.14)
          : theme.colorScheme.surfaceContainerHighest,
      child: isOnline
          ? Text(
              _friendLabel(friend).characters.first.toUpperCase(),
              style: const TextStyle(
                color: _onlineFriendColor,
                fontWeight: FontWeight.w700,
                fontSize: 22,
              ),
            )
          : Icon(
              Icons.person_rounded,
              size: 28,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.36),
            ),
    );
  }
}

class _NearbyAvatar extends StatelessWidget {
  const _NearbyAvatar();

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: _nearbyColor.withValues(alpha: 0.14),
      child: const Icon(
        Icons.wifi_tethering_rounded,
        size: 28,
        color: _nearbyColor,
      ),
    );
  }
}

Color _deviceAccent(String os) {
  switch (os.toLowerCase()) {
    case 'android':
      return const Color(0xFF34A853);
    case 'ios':
      return const Color(0xFF2478FF);
    case 'windows':
      return const Color(0xFF0067C0);
    case 'macos':
      return const Color(0xFF5C6BC0);
    case 'web':
      return const Color(0xFFEA8600);
    default:
      return AppTokens.signalBlue;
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
