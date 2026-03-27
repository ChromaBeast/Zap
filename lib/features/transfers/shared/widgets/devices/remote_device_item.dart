import 'package:flutter/material.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';

part 'remote_device_item_styles.dart';

class RemoteDeviceItem extends StatelessWidget {
  final DeviceModel device;
  final VoidCallback? onSend;
  final VoidCallback? onResendLast;
  final String? lastSharedFileName;
  final bool isRecent;

  const RemoteDeviceItem({
    super.key,
    required this.device,
    this.onSend,
    this.onResendLast,
    this.lastSharedFileName,
    this.isRecent = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryText = theme.colorScheme.onSurface.withValues(alpha: 0.5);
    final accentColor =
        device.isOnline ? _remoteDevicePlatformColor(device.os) : secondaryText;
    final availabilityLabel = device.isOnline
        ? 'Online now'
        : 'Last seen ${_formatRelativeTime(device.lastSeen)}';
    final lastFileLabel = lastSharedFileName?.trim();

    return AppCard(
      onTap: onSend,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(_remoteDeviceIcon(device.os), color: accentColor, size: 22),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  isRecent
                      ? 'Recent'
                      : (device.isOnline ? 'Online' : 'Offline'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            device.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            availabilityLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: secondaryText,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lastFileLabel == null || lastFileLabel.isEmpty
                ? 'Tap to pick files and send.'
                : 'Last file: $lastFileLabel',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: onSend,
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.primaryColor,
                    backgroundColor:
                        AppTheme.primaryColor.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Choose File',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ),
              if (onResendLast != null &&
                  lastFileLabel != null &&
                  lastFileLabel.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onResendLast,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.onSurface,
                      side: BorderSide(
                        color: theme.dividerColor.withValues(alpha: 0.9),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Resend Last',
                      style:
                          TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

}
