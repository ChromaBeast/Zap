import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

/// Segmented toggle in the home screen header area.
/// "My Devices" = default (off). "Everyone" = open discovery for 15 mins.
class DiscoveryModeSelector extends StatelessWidget {
  const DiscoveryModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final discovery = Get.find<DiscoveryService>();

    return Obx(() {
      final active = discovery.isDiscoverable.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(3),
          child: Row(
            children: [
              _Chip(
                label: 'My Devices',
                icon: Icons.devices_other_rounded,
                selected: !active,
                onTap: () => discovery.disable(),
              ),
              _Chip(
                label: 'Everyone',
                icon: Icons.wifi_tethering_rounded,
                selected: active,
                onTap: () => discovery.enable(),
              ),
            ],
          ),
        ),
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
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

