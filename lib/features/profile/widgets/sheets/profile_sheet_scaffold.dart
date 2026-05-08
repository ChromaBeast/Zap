import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';

class ProfileSheetScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const ProfileSheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final dividerColor = Theme.of(context).dividerColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.58);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: AppResources.height * 0.88),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: TextStyle(fontSize: 13, color: subtitleColor),
              ),
            ],
            const SizedBox(height: 20),
            Flexible(
              child: SingleChildScrollView(child: child),
            ),
          ],
        ),
      ),
    );
  }
}
