import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

class DeterministicAvatarIcon {
  static const List<IconData> _icons = [
    Icons.bolt_rounded,
    Icons.flash_on_rounded,
    Icons.hub_rounded,
    Icons.wifi_tethering_rounded,
    Icons.rocket_launch_rounded,
    Icons.auto_awesome_rounded,
    Icons.handyman_rounded,
    Icons.memory_rounded,
  ];

  static IconData resolve({
    String? uid,
    String? email,
    String? displayName,
  }) {
    final seed = _seedFor(
      uid: uid,
      email: email,
      displayName: displayName,
    );
    if (seed.isEmpty) return _icons.first;
    final hash = seed.runes.fold<int>(0, (value, rune) => value + rune);
    return _icons[hash % _icons.length];
  }

  static String _seedFor({
    String? uid,
    String? email,
    String? displayName,
  }) {
    for (final candidate in [uid, email, displayName]) {
      final normalized = candidate?.trim().toLowerCase() ?? '';
      if (normalized.isNotEmpty) return normalized;
    }
    return '';
  }
}

class DeterministicAvatar extends StatelessWidget {
  const DeterministicAvatar({
    super.key,
    this.uid,
    this.email,
    this.displayName,
    this.radius = 24,
    this.iconSize,
    this.onTap,
  });

  final String? uid;
  final String? email;
  final String? displayName;
  final double radius;
  final double? iconSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = AppTokens.isDark(context);
    final resolvedIcon = DeterministicAvatarIcon.resolve(
      uid: uid,
      email: email,
      displayName: displayName,
    );
    final avatar = Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // Same soft friend tint as AppAvatar initials (Figma "Avatar").
        color: dark
            ? AppTokens.signalPurple.withValues(alpha: 0.18)
            : const Color(0xFFF5E8FD),
      ),
      alignment: Alignment.center,
      child: Icon(
        resolvedIcon,
        size: iconSize ?? radius * 0.78,
        color: dark ? AppTokens.signalPurple : AppTokens.friendStrong,
      ),
    );

    if (onTap == null) return avatar;
    return InkResponse(
      onTap: onTap,
      radius: radius + 8,
      child: avatar,
    );
  }
}
