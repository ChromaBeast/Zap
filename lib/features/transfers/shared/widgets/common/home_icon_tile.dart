import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Tones used by the redesign's tinted icon tiles.
enum HomeTone { blue, teal, purple, green, danger, amber, neutral }

/// Tone colours that stay AA-legible in light mode and soft in dark mode.
class HomeToneColors {
  const HomeToneColors._();

  static Color foreground(BuildContext context, HomeTone tone) {
    final dark = AppTokens.isDark(context);
    return switch (tone) {
      HomeTone.blue => AppTokens.accentFor(context),
      HomeTone.teal => dark ? AppTokens.tealSignal : AppTokens.nearbyStrong,
      HomeTone.purple => dark ? AppTokens.signalPurple : AppTokens.friendStrong,
      HomeTone.green => AppTokens.successFor(context),
      HomeTone.danger => AppTokens.dangerFor(context),
      HomeTone.amber => dark ? AppTokens.signalAmber : AppTokens.warningStrong,
      HomeTone.neutral => AppTokens.mutedTextFor(context),
    };
  }

  static Color tint(BuildContext context, HomeTone tone) {
    if (tone == HomeTone.neutral) return AppTokens.elevatedFor(context);
    if (AppTokens.isDark(context)) {
      return foreground(context, tone).withValues(alpha: 0.16);
    }
    return switch (tone) {
      HomeTone.blue => AppTokens.tintBlue,
      HomeTone.teal => AppTokens.tintTeal,
      HomeTone.purple => AppTokens.tintPurple,
      HomeTone.green => AppTokens.successSoft,
      HomeTone.danger => AppTokens.tintDanger,
      HomeTone.amber || HomeTone.neutral => AppTokens.tintAmber,
    };
  }
}

/// Rounded-square tile with a tone tint fill and a tone icon.
class HomeIconTile extends StatelessWidget {
  const HomeIconTile({
    super.key,
    required this.icon,
    this.tone = HomeTone.blue,
    this.size = 40,
    this.iconSize,
    this.foreground,
    this.background,
  });

  final IconData icon;
  final HomeTone tone;
  final double size;
  final double? iconSize;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? HomeToneColors.tint(context, tone),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(
        icon,
        size: iconSize ?? (size >= 48 ? 22 : 20),
        color: foreground ?? HomeToneColors.foreground(context, tone),
      ),
    );
  }
}

/// Section title (17/700) with an optional accent "See all"-style action.
class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: AppTokens.titleLg.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
          ),
        ),
        if (trailing != null) trailing!,
        if (trailing != null && actionLabel != null && onAction != null)
          const SizedBox(width: AppTokens.space8),
        if (actionLabel != null && onAction != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(AppTokens.r8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space4,
                vertical: AppTokens.space4,
              ),
              child: Text(
                actionLabel!,
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.accentFor(context),
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
