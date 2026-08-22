import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

/// Translucent panel holding an auth screen's title, form and footer.
///
/// The accent lives in exactly one place: the lit top edge. An earlier revision
/// also drew a 40x3 blue bar under it, which read as a drag handle on a card
/// that does not drag, and doubled the accent on a single surface.
class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.transitionKey,
  });

  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;

  /// Set this when a screen swaps its whole card content in place, as
  /// forgot-password does on its way to "check your inbox". Changing the value
  /// cross-fades title, subtitle, form and footer as one unit instead of
  /// hard-cutting them.
  final Object? transitionKey;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final radius = BorderRadius.circular(AppTokens.radiusXl);

    return DecoratedBox(
      // One shadow, tinted to the accent rather than pure black, cast downward
      // so it agrees with the light source the rest of the app assumes. The
      // previous pair fought each other: `shadowMd` below plus a blue glow
      // above, which flattened the card instead of lifting it.
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: AppTokens.signalBlue.withValues(alpha: isDark ? 0.18 : 0.12),
            blurRadius: 32,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: AppGlassCard(
        // Held under 20: the fill below is already 0.65-0.85 alpha, so a heavier
        // sigma buys no visible frost while costing a full backdrop pass over
        // the animated ambient layer every frame.
        blur: 12,
        opacity: isDark ? 0.65 : 0.85,
        borderRadius: AppTokens.radiusXl,
        accentBorderTop: AppTokens.signalBlue.withValues(alpha: 0.55),
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space24,
          AppTokens.space24,
          AppTokens.space24,
          AppTokens.space24,
        ),
        child: _content(context),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final dividerColor = AppTokens.borderFor(context).withValues(alpha: 0.15);
    final column = Column(
      key: transitionKey == null ? null : ValueKey<Object>(transitionKey!),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTokens.displayLg.copyWith(
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTokens.body.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        form,
        if (footer != null) ...[
          const SizedBox(height: AppTokens.space24),
          Divider(color: dividerColor, thickness: 1, height: 1),
          const SizedBox(height: AppTokens.space12),
          footer!,
        ],
      ],
    );

    if (transitionKey == null) return column;

    return AnimatedSwitcher(
      duration: AppMotion.fadeFor(context, AppMotion.normal),
      switchInCurve: AppMotion.emphasizedOut,
      switchOutCurve: AppMotion.emphasizedOut,
      // Top-pinned and passthrough so the card keeps the stretch width it would
      // have had, and grows downward instead of shifting its heading.
      layoutBuilder: (currentChild, previousChildren) => Stack(
        fit: StackFit.passthrough,
        alignment: Alignment.topCenter,
        children: [
          ...previousChildren,
          if (currentChild != null) currentChild,
        ],
      ),
      child: column,
    );
  }
}
