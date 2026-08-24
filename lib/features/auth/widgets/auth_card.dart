import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_header.dart';

/// Elevated container holding an auth screen's header, form and footer.
///
/// Designed with crisp borders, soft ambient elevation, and clean typography
/// matching the modern inspiration aesthetic without heavy backdrop filters.
class AuthCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;
  final bool showBrand;
  final Object? transitionKey;

  const AuthCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.showBrand = true,
    this.transitionKey,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final radius = BorderRadius.circular(AppTokens.r24);

    return Container(
      decoration: BoxDecoration(
        color: AppTokens.surfaceFor(context),
        borderRadius: radius,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : AppTokens.borderFor(context).withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.40)
                : AppTokens.signalBlue.withValues(alpha: 0.08),
            blurRadius: 28,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final dividerColor = AppTokens.borderFor(context).withValues(alpha: 0.12);
    final column = Column(
      key: transitionKey == null ? null : ValueKey<Object>(transitionKey!),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeader(
          title: title,
          subtitle: subtitle,
          showBrand: showBrand,
        ),
        const SizedBox(height: AppTokens.space24),
        form,
        if (footer != null) ...[
          const SizedBox(height: AppTokens.space20),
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
