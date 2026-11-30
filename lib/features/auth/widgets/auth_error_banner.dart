import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';

/// Inline danger banner shown above an auth form after a failed submit.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({
    super.key,
    required this.feedback,
    required this.onDismiss,
  });

  final AuthFeedbackMessage feedback;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final danger = AppTokens.dangerFor(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color:
              danger.withValues(alpha: AppTokens.isDark(context) ? 0.16 : 0.1),
          borderRadius: BorderRadius.circular(AppTokens.r16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(LucideIcons.circle_exclamation_point, size: 20, color: danger),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    feedback.title,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  if (feedback.detail.isNotEmpty) ...[
                    const SizedBox(height: AppTokens.space2),
                    Text(
                      feedback.detail,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: AppCopy.text('ui265915f3'),
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              icon: Icon(LucideIcons.x, size: 18, color: danger),
            ),
          ],
        ),
      ),
    );
  }
}
