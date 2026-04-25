import 'package:flutter/material.dart';

class SetupProgressCard extends StatelessWidget {
  const SetupProgressCard({
    super.key,
    required this.readyCount,
    required this.allReady,
  });

  final int readyCount;
  final bool allReady;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = allReady ? Colors.teal : theme.colorScheme.primary;
    final subtitle = allReady
        ? 'Your device is ready for reliable transfers.'
        : 'Complete these checks before your first transfer.';
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(
              allReady ? Icons.verified_rounded : Icons.build_circle_outlined,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Setup progress: $readyCount/4',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SetupChecklistTile extends StatelessWidget {
  const SetupChecklistTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ready,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final bool ready;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(
          ready
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          color: ready ? Colors.teal : Theme.of(context).colorScheme.primary,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: ready
            ? const Text('Ready')
            : TextButton(
                onPressed: onPressed,
                child: const Text('Enable'),
              ),
      ),
    );
  }
}
