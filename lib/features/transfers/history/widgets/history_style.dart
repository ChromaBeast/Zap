import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Semantic tone for History status pills, icon tiles and banners.
enum HistoryTone { success, warning, danger, info, neutral }

extension HistoryToneColors on HistoryTone {
  /// AA-safe foreground for text and small icons.
  Color fg(BuildContext context) {
    final dark = AppTokens.isDark(context);
    return switch (this) {
      HistoryTone.success => AppTokens.successFor(context),
      HistoryTone.warning =>
        dark ? AppTokens.signalAmber : AppTokens.warningStrong,
      HistoryTone.danger => AppTokens.dangerFor(context),
      HistoryTone.info => AppTokens.accentFor(context),
      HistoryTone.neutral => AppTokens.mutedTextFor(context),
    };
  }

  /// Quiet tint used behind the foreground.
  Color tint(BuildContext context) {
    final alpha = AppTokens.isDark(context) ? 0.18 : 0.12;
    return switch (this) {
      HistoryTone.success => AppTokens.isDark(context)
          ? AppTokens.signalGreen.withValues(alpha: alpha)
          : AppTokens.successTint,
      HistoryTone.warning => AppTokens.signalAmber.withValues(alpha: alpha),
      HistoryTone.danger => AppTokens.signalRose.withValues(alpha: alpha),
      HistoryTone.info => AppTokens.signalBlue.withValues(alpha: alpha),
      HistoryTone.neutral => AppTokens.elevatedFor(context),
    };
  }
}

/// Maps the shared status presentation colour onto a [HistoryTone].
HistoryTone historyToneForColor(Color color) {
  if (color == Colors.green) return HistoryTone.success;
  if (color == Colors.orange) return HistoryTone.neutral;
  return HistoryTone.danger;
}

/// Neutral card: radius 20, card fill, hairline border, no shadow.
BoxDecoration historyCardDecoration(
  BuildContext context, {
  bool selected = false,
}) {
  return BoxDecoration(
    color:
        selected ? HistoryTone.info.tint(context) : AppTokens.cardFor(context),
    borderRadius: BorderRadius.circular(AppTokens.r20),
    border: Border.all(
      color: selected
          ? AppTokens.accentFor(context)
          : AppTokens.subtleBorderFor(context),
      width: selected ? 1.5 : 1,
    ),
  );
}

/// Status pill: dot + 12/500 label on a tone tint.
class HistoryStatusPill extends StatelessWidget {
  const HistoryStatusPill({super.key, required this.label, required this.tone});

  final String label;
  final HistoryTone tone;

  @override
  Widget build(BuildContext context) {
    final fg = tone.fg(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.tint(context),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTokens.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.2,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon tile: tone tint background, tone icon, radius 12.
class HistoryIconTile extends StatelessWidget {
  const HistoryIconTile({
    super.key,
    required this.icon,
    required this.tone,
    this.size = 44,
    this.iconSize = 22,
  });

  final IconData icon;
  final HistoryTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.tint(context),
        borderRadius: BorderRadius.circular(
          size >= 56 ? AppTokens.r16 : AppTokens.r12,
        ),
      ),
      child: Icon(icon, size: iconSize, color: tone.fg(context)),
    );
  }
}

/// Grouped-list label: 11/600 uppercase, tertiary ink.
class HistorySectionLabel extends StatelessWidget {
  const HistorySectionLabel(this.text, {super.key, this.padding});

  final String text;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontFamily: AppTokens.fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: AppTokens.trackingCaps,
          color: AppTokens.tertiaryTextFor(context),
        ),
      ),
    );
  }
}
