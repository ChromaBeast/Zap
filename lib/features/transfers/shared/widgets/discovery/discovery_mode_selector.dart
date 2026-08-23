import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_sheet.dart';
import 'package:zap/app/theme/app_theme.dart';

class DiscoveryModeSelector extends StatelessWidget {
  const DiscoveryModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final discovery = Zap.maybeFind<OfflineNearbyService>(
      from: 'DiscoveryModeSelector.build',
    );
    final nearbySupported = CapabilityDetector.hasNearbyDiscoverySupport();
    if (discovery == null && nearbySupported) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);

    return AppSignalBuilder(() {
      final active = discovery?.isDiscoverable.value ?? false;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: theme.cardColor.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(22),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.82),
                ),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  _Chip(
                    label: 'My Devices',
                    icon: Icons.devices_other_rounded,
                    selected: !active,
                    onTap: () async {
                      await discovery?.disable();
                    },
                  ),
                  if (nearbySupported)
                    _Chip(
                      label: 'Nearby',
                      icon: Icons.wifi_tethering_rounded,
                      selected: active,
                      onTap: () async {
                        final service = discovery!;
                        final enabled = await service.enable();
                        if (!enabled) {
                          await showReceiveOptionsSheet(service);
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            active
                ? 'Visible to nearby devices on this network'
                : 'Only your signed-in devices',
            textAlign: TextAlign.center,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
        ],
      );
    });
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? AppTheme.primaryColor : Colors.transparent;
    final fg = selected
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.68);

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryColor.withValues(alpha: 0.24),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: fg,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
