import 'package:flutter/material.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';
import 'package:unishare_app/core/models/device_model.dart';

class RemoteDeviceItem extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback? onSend;

  const RemoteDeviceItem({
    super.key,
    required this.device,
    this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    switch (device.os.toLowerCase()) {
      case 'android':
        icon = Icons.android;
        break;
      case 'ios':
        icon = Icons.phone_iphone;
        break;
      case 'windows':
        icon = Icons.window;
        break;
      case 'macos':
        icon = Icons.computer;
        break;
      default:
        icon = Icons.devices;
    }

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: device.isOnline
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: device.isOnline ? Colors.green : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  device.isOnline
                      ? 'Online'
                      : 'Last seen: ${_formatTime(device.lastSeen)}',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        device.isOnline ? Colors.green : AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (device.isOnline)
            ElevatedButton(
              onPressed: onSend,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Send'),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
