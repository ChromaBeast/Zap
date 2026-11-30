import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_brand_mark.dart';
import 'package:zap/features/auth/widgets/auth_hero_icon.dart';

/// Auth screen header: optional brand row or leading widget, optional hero
/// icon, then a 28/700 title and a 15/400 secondary subtitle.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBrand;
  final Widget? leading;
  final IconData? heroIcon;
  final Color? heroTone;
  final bool centered;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBrand = true,
    this.leading,
    this.heroIcon,
    this.heroTone,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final align = centered ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(height: AppTokens.space24),
        ] else if (showBrand) ...[
          const AuthBrandMark(),
          const SizedBox(height: AppTokens.space40),
        ],
        if (heroIcon != null) ...[
          AuthHeroIcon(
            icon: heroIcon!,
            tone: heroTone,
            size: centered ? 88 : 64,
          ),
          const SizedBox(height: AppTokens.space16),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: align,
            style:
                (centered ? AppTokens.displayMd : AppTokens.displayLg).copyWith(
              color: AppTokens.textFor(context),
              letterSpacing: AppTokens.trackingTight,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          subtitle,
          textAlign: align,
          style: AppTokens.body.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}
