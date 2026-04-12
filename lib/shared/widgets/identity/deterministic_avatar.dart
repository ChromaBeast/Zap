import 'package:flutter/material.dart';
import 'package:zap/app/theme/app_theme.dart';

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
    final theme = Theme.of(context);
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
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.82),
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        resolvedIcon,
        size: iconSize ?? radius * 0.78,
        color: AppTheme.primaryColor,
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
