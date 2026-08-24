import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';

/// Forced-update / Shorebird restart gate shown before authentication.
///
/// Deliberately a standalone full-screen gate rather than an [AuthCard]
/// layout, but it speaks the same design language: breathe ambient behind a
/// glass panel lit by a single signal-blue accent, token typography, and
/// [AppButton] actions. The old hand-rolled surface-to-primary gradient is
/// subsumed by the ambient wash, which is already signal-blue and dark-aware.
class AuthUpdateGateScreen extends StatelessWidget {
  const AuthUpdateGateScreen({
    super.key,
    required this.state,
  });

  final AuthUpdateGateState state;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final radius = BorderRadius.circular(AppTokens.radiusXl);

    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalBlue,
      body: Center(
        child: SingleChildScrollView(
          // Scrollable so a long localized message or large text scale can
          // never clip the actions off a small screen.
          padding: const EdgeInsets.symmetric(vertical: AppTokens.space24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: DecoratedBox(
              // Same single downward, accent-tinted shadow as AuthCard.
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: AppTokens.signalBlue
                        .withValues(alpha: isDark ? 0.18 : 0.12),
                    blurRadius: 32,
                    spreadRadius: -4,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: AppGlassCard(
                blur: 12,
                opacity: isDark ? 0.65 : 0.85,
                borderRadius: AppTokens.radiusXl,
                accentBorderTop: AppTokens.signalBlue.withValues(alpha: 0.55),
                padding: const EdgeInsets.all(AppTokens.space24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _UpdateHeader(state: state),
                    const SizedBox(height: AppTokens.space24),
                    Text(
                      state.title,
                      textAlign: TextAlign.center,
                      style: AppTokens.displayLg.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AppTokens.body.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    _VersionChip(versionLabel: state.currentVersionLabel),
                    const SizedBox(height: AppTokens.space24),
                    if (state.isChecking)
                      const Padding(
                        padding: EdgeInsets.only(bottom: AppTokens.space16),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    AppButton(
                      label: state.primaryActionLabel,
                      variant: AppButtonVariant.primary,
                      // Loading takes over only where the action is unavailable
                      // anyway, so tap availability matches the previous
                      // enabled/disabled FilledButton in every combination.
                      isLoading:
                          state.isChecking && !state.primaryActionEnabled,
                      onTap: state.primaryActionEnabled
                          ? state.onPrimaryAction
                          : null,
                      fullWidth: true,
                    ),
                    if (state.showSecondaryAction) ...[
                      const SizedBox(height: AppTokens.space12),
                      AppButton(
                        label: state.secondaryActionLabel!,
                        variant: AppButtonVariant.ghost,
                        onTap: state.onSecondaryAction,
                        fullWidth: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdateHeader extends StatelessWidget {
  const _UpdateHeader({required this.state});

  final AuthUpdateGateState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 76,
          height: 76,
          decoration: BoxDecoration(
            color: AppTokens.signalBlue.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            boxShadow: AppTokens.glow(AppTokens.signalBlue, 28),
          ),
          child: Icon(
            state.isBlockingUpdate
                ? Icons.system_update_alt_rounded
                : Icons.sync,
            size: 38,
            color: AppTokens.signalBlue,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          state.isBlockingUpdate ? 'Zap update' : 'Update check',
          textAlign: TextAlign.center,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.signalBlue,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _VersionChip extends StatelessWidget {
  const _VersionChip({required this.versionLabel});

  final String versionLabel;

  @override
  Widget build(BuildContext context) {
    return Align(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space8,
        ),
        decoration: BoxDecoration(
          color: AppTokens.elevatedFor(context),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
        ),
        child: Text(
          versionLabel.isEmpty
              ? 'Version unavailable'
              : 'Current version: $versionLabel',
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
