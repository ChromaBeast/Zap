import 'package:flutter/material.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';

class EmptyDevicesCard extends StatelessWidget {
  const EmptyDevicesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.devices_rounded,
              size: 30,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.48),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No other devices signed in yet',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in on another device, or switch to Nearby mode to share across the current Wi-Fi or hotspot.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
