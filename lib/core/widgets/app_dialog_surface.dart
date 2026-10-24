import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Desktop-adapted modal dialog surface for large screens and Windows.
class AppDialogSurface extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget>? actions;

  const AppDialogSurface({
    super.key,
    this.title,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r24),
        border: Border.all(
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
        ),
        boxShadow: AppTokens.shadowMd,
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: AppTokens.titleLg.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    tooltip: AppCopy.text('uicd86acc3'),
                    icon: const Icon(LucideIcons.x, size: 20),
                    color: AppTokens.mutedTextFor(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppTokens.space12,
              runSpacing: AppTokens.space8,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}
