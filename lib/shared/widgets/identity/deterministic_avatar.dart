import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class DeterministicAvatarIcon {
  static const List<IconData> _icons = [
    LucideIcons.zap,
    LucideIcons.sparkle,
    LucideIcons.network,
    LucideIcons.radio_tower,
    LucideIcons.rocket,
    LucideIcons.sparkles,
    LucideIcons.wrench,
    LucideIcons.cpu,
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
        // Same neutral fill as AppAvatar initials.
        color: AppTokens.elevatedFor(context),
      ),
      alignment: Alignment.center,
      child: Icon(
        resolvedIcon,
        size: iconSize ?? radius * 0.78,
        color: AppTokens.textFor(context),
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
