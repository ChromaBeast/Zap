import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_haptics.dart';
import 'package:zap/core/widgets/app_shake.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';

/// Inline danger banner shown above an auth form after a failed submit.
///
/// It arrives with a shake and a warning buzz, like a lock screen refusing a
/// wrong passcode, so a failed sign-in is felt as well as read.
class AuthErrorBanner extends StatefulWidget {
  const AuthErrorBanner({
    super.key,
    required this.feedback,
    required this.onDismiss,
  });

  final AuthFeedbackMessage feedback;
  final VoidCallback onDismiss;

  @override
  State<AuthErrorBanner> createState() => _AuthErrorBannerState();
}

class _AuthErrorBannerState extends State<AuthErrorBanner> {
  @override
  void initState() {
    super.initState();
    AppHaptics.fire(AppHapticTier.warning);
  }

  @override
  void didUpdateWidget(covariant AuthErrorBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.feedback, widget.feedback)) {
      AppHaptics.fire(AppHapticTier.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShake(
      trigger: widget.feedback,
      shakeOnMount: true,
      child: _BannerBody(
        feedback: widget.feedback,
        onDismiss: widget.onDismiss,
      ),
    );
  }
}

class _BannerBody extends StatelessWidget {
  const _BannerBody({required this.feedback, required this.onDismiss});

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
            // Full 48dp target: the icon stays small, the tap area does not.
            IconButton(
              tooltip: AppCopy.text('ui265915f3'),
              onPressed: onDismiss,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              padding: EdgeInsets.zero,
              icon: Icon(LucideIcons.x, size: 18, color: danger),
            ),
          ],
        ),
      ),
    );
  }
}
