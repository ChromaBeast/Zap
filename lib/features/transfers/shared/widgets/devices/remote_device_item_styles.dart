part of 'remote_device_item.dart';

IconData _remoteDeviceIcon(String os) {
  switch (os.toLowerCase()) {
    case 'android':
      return Icons.android;
    case 'ios':
      return Icons.phone_iphone;
    case 'windows':
      return Icons.window;
    case 'macos':
      return Icons.laptop_mac;
    default:
      return Icons.devices;
  }
}

Color _remoteDevicePlatformColor(String os) {
  switch (os.toLowerCase()) {
    case 'android':
      return const Color(0xFF3DDC84);
    case 'ios':
      return const Color(0xFF007AFF);
    case 'windows':
      return const Color(0xFF00BCF2);
    case 'macos':
      return const Color(0xFF888888);
    default:
      return AppTheme.primaryColor;
  }
}

String _formatRelativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes}m ago';
  if (diff.inDays < 1) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}
