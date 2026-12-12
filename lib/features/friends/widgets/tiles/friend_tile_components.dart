import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_avatar.dart';

export 'friend_empty_icon.dart';

/// Up to two initials ("Sanya Joshi" → "SJ", "aditi@x" → "A").
String friendInitials(String label) {
  final words = label
      .trim()
      .split(RegExp(r'[\s._@-]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return '?';
  if (words.length == 1 || label.contains('@')) {
    return words.first.characters.first.toUpperCase();
  }
  return (words[0].characters.first + words[1].characters.first).toUpperCase();
}

/// Figma "Avatar": friend-tinted initials with an optional presence dot.
class FriendAvatar extends StatelessWidget {
  const FriendAvatar({
    super.key,
    required this.label,
    this.photoUrl,
    this.online = false,
    this.size = 40,
  });

  final String label;
  final String? photoUrl;
  final bool online;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AppAvatar(
      size: size,
      imageUrl: photoUrl,
      initials: friendInitials(label),
      statusColor: online ? AppTokens.successFor(context) : null,
    );
  }
}

enum FriendPillTone { neutral, accent, success, friend }

/// Figma "Status Pill": 6px dot + 12/500 label on a tint.
class FriendStatusPill extends StatelessWidget {
  const FriendStatusPill({super.key, required this.label, required this.tone});

  final String label;
  final FriendPillTone tone;

  @override
  Widget build(BuildContext context) {
    final dark = AppTokens.isDark(context);
    final (Color fill, Color ink) = switch (tone) {
      FriendPillTone.neutral => (
          AppTokens.elevatedFor(context),
          AppTokens.mutedTextFor(context),
        ),
      FriendPillTone.accent => (
          AppTokens.brandFor(context).withValues(alpha: dark ? 0.18 : 0.12),
          AppTokens.accentFor(context),
        ),
      FriendPillTone.success => (
          dark
              ? AppTokens.signalGreen.withValues(alpha: 0.16)
              : AppTokens.successTint,
          AppTokens.successFor(context),
        ),
      FriendPillTone.friend => (
          AppTokens.signalPurple.withValues(alpha: dark ? 0.18 : 0.12),
          dark ? AppTokens.signalPurple : AppTokens.friendStrong,
        ),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTokens.label.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0,
              height: 1.33,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Grouped list container: card fill, radius 20, hairline, no shadow.
class FriendGroupCard extends StatelessWidget {
  const FriendGroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

/// Uppercase 12/600 section label ("ONLINE · 3").
class FriendSectionLabel extends StatelessWidget {
  const FriendSectionLabel({super.key, required this.text, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: AppTokens.label.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: AppTokens.trackingCaps,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Name + secondary line used by every friend row.
class FriendTileText extends StatelessWidget {
  const FriendTileText({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTokens.titleMd.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 1.4,
            letterSpacing: 0,
            color: AppTokens.textFor(context),
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTokens.bodyMd.copyWith(
              fontSize: 13,
              height: 1.5,
              color: AppTokens.mutedTextFor(context),
            ),
          ),
        ],
      ],
    );
  }
}

/// 44px round icon button; [filled] adds the quiet card-tone fill.
class FriendIconButton extends StatelessWidget {
  const FriendIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.filled = false,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 20,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      style: IconButton.styleFrom(
        backgroundColor:
            filled ? AppTokens.elevatedFor(context) : Colors.transparent,
        foregroundColor: color ?? AppTokens.textFor(context),
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(icon),
    );
  }
}

/// Figma "Button / Compact" tonal accent (40px, radius 12).
class FriendTonalButton extends StatelessWidget {
  const FriendTonalButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 40),
        fixedSize: const Size.fromHeight(40),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        backgroundColor: AppTokens.brandFor(context).withValues(
          alpha: AppTokens.isDark(context) ? 0.18 : 0.12,
        ),
        foregroundColor: AppTokens.accentFor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r12),
        ),
        textStyle: AppTokens.label.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
      ),
      child: Text(label),
    );
  }
}
