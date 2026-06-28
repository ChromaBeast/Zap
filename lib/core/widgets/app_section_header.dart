import 'package:flutter/material.dart';

class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool dim;
  final Color? color;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.actionLabel,
    this.onAction,
    this.dim = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final resolvedAction = action ?? actionLabel;
    final textColor = color ?? cs.onSurface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
      child: Row(
        children: [
          Opacity(
            opacity: dim ? 0.6 : 1,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
          if (resolvedAction != null) ...[
            const Spacer(),
            GestureDetector(
              onTap: onAction,
              child: Text(
                resolvedAction,
                style: TextStyle(fontSize: 12, color: cs.primary),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
