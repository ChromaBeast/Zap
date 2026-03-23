import 'package:flutter/material.dart';

class EmptyDevicesCard extends StatelessWidget {
  const EmptyDevicesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.devices,
              size: 48, color: Theme.of(context).dividerColor),
          const SizedBox(height: 16),
          Text(
            'No other devices logged in.\n'
            'Log in on another device or switch to Nearby mode to share on this network.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).disabledColor,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
