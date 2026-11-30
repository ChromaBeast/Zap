import 'dart:async';

import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_hero_icon.dart';

/// Forced-update / Shorebird restart gate shown before authentication.
///
/// A calm, centred status screen: an 88px tinted hero icon, title, message, a
/// small accent status line, the actions, and the current version pinned to
/// the bottom.
class AuthUpdateGateScreen extends StatelessWidget {
  const AuthUpdateGateScreen({
    super.key,
    required this.state,
  });

  final AuthUpdateGateState state;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.accentFor(context);
    return Scaffold(
      backgroundColor: AppTokens.backgroundFor(context),
      body: _ArrivalTapGuard(
        child: SafeArea(
          child: LayoutBuilder(
            // Scrollable so a long localized message or large text scale can
            // never clip the actions off a small screen.
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space24,
                vertical: AppTokens.space24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 440,
                    minHeight: (constraints.maxHeight - AppTokens.space48)
                        .clamp(0.0, double.infinity),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppTokens.space24),
                      _body(context, accent),
                      Padding(
                        padding: const EdgeInsets.only(top: AppTokens.space32),
                        child: Text(
                          state.currentVersionLabel.isEmpty
                              ? AppCopy.text('uiedd06259')
                              : AppCopy.text('ui1609c444',
                                  [(state.currentVersionLabel).toString()]),
                          textAlign: TextAlign.center,
                          style: AppTokens.bodyMd.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppTokens.mutedTextFor(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, Color accent) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: AuthHeroIcon(
            icon: state.isBlockingUpdate
                ? LucideIcons.download
                : LucideIcons.refresh_cw,
            size: 88,
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        Semantics(
          header: true,
          child: Text(
            state.title,
            textAlign: TextAlign.center,
            style: AppTokens.displayMd.copyWith(
              color: AppTokens.textFor(context),
            ),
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (state.isChecking) ...[
              AppProgressIndicator(size: 14, strokeWidth: 2, color: accent),
              const SizedBox(width: AppTokens.space8),
            ],
            Flexible(
              child: Text(
                state.isBlockingUpdate
                    ? AppCopy.text('uia9789e95')
                    : AppCopy.text('ui642d8934'),
                textAlign: TextAlign.center,
                style: AppTokens.bodyMd.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.space32),
        AuthButton(
          label: state.primaryActionLabel,
          // Loading takes over only where the action is unavailable anyway, so
          // tap availability matches the previous enabled/disabled button in
          // every combination.
          isLoading: state.isChecking && !state.primaryActionEnabled,
          onTap: state.primaryActionEnabled ? state.onPrimaryAction : null,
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
    );
  }
}

/// Ignores taps for a moment after the gate appears, so a tap aimed at the
/// screen it replaced (e.g. onboarding's Continue) cannot hit "Restart app".
class _ArrivalTapGuard extends StatefulWidget {
  const _ArrivalTapGuard({required this.child});

  final Widget child;

  @override
  State<_ArrivalTapGuard> createState() => _ArrivalTapGuardState();
}

class _ArrivalTapGuardState extends State<_ArrivalTapGuard> {
  static const _delay = Duration(milliseconds: 700);
  bool _armed = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_delay, () {
      if (mounted) setState(() => _armed = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AbsorbPointer(absorbing: !_armed, child: widget.child);
}
