import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class ProfileDeviceCard extends StatelessWidget {
  final String name;
  final String os;
  final bool active;
  final VoidCallback onRemove;

  const ProfileDeviceCard({
    super.key,
    required this.name,
    required this.os,
    required this.active,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      child: Row(
        children: [
          Icon(_iconFor(os), color: ZapTokens.signalBlue),
          const SizedBox(width: ZapTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: ZapTokens.space4),
                ZapStatusBadge(
                  status: active ? ZapStatus.success : ZapStatus.pending,
                  label: active ? 'Active now' : 'Offline',
                ),
              ],
            ),
          ),
          ZapIconButton(
            icon: Icons.close_rounded,
            tooltip: 'Remove device',
            onTap: onRemove,
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String os) {
    final normalized = os.toLowerCase();
    if (normalized.contains('android')) return Icons.phone_android_rounded;
    if (normalized.contains('ios')) return Icons.phone_iphone_rounded;
    if (normalized.contains('windows')) return Icons.laptop_windows_rounded;
    if (normalized.contains('mac')) return Icons.laptop_mac_rounded;
    return Icons.devices_rounded;
  }
}
