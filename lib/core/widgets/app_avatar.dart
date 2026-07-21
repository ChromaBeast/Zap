import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

// A palette of muted, brand-adjacent hues used for deterministic avatar
// backgrounds. These are intentionally de-saturated so text initials remain
// legible at all times.
const _avatarPalette = [
  Color(0xFF1E4D8C), // muted navy-blue
  Color(0xFF1A5C4A), // muted teal-green
  Color(0xFF7A3A1E), // muted amber-brown
  Color(0xFF4A2080), // muted indigo
  Color(0xFF5A1A3A), // muted rose-plum
  Color(0xFF2A4A30), // muted forest
  Color(0xFF3A3A1E), // muted olive
  Color(0xFF1E3A5A), // muted steel-blue
];

/// Returns a stable color derived from [seed] by hashing its characters.
Color _deterministicColor(String seed) {
  if (seed.isEmpty) return _avatarPalette.first;
  final hash = seed.runes.fold<int>(0, (v, r) => v * 31 + r);
  return _avatarPalette[hash.abs() % _avatarPalette.length];
}

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final Color? statusColor;
  final IconData? fallbackIcon;
  /// When provided, used as the avatar background.
  /// When null and [imageUrl] is also null, a deterministic color is derived
  /// from [initials] so every user gets a consistent, distinct background.
  final Color? bgColor;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 48,
    this.statusColor,
    this.fallbackIcon,
    this.bgColor,
  });

  Color _getBgColor(BuildContext context, String? bg) {
    switch (bg?.toLowerCase()) {
      case 'purple':
        return AppTokens.signalPurple;
      case 'blue':
        return AppTokens.signalBlue;
      case 'green':
        return AppTokens.signalGreen;
      case 'amber':
        return AppTokens.signalAmber;
      case 'rose':
        return AppTokens.signalRose;
      case 'dark':
        return const Color(0xFF374151);
      default:
        return AppTokens.elevatedFor(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAsset = imageUrl?.startsWith('assets/') == true;

    Color resolvedBg;
    if (bgColor != null) {
      resolvedBg = bgColor!;
    } else if (isAsset) {
      final uri = Uri.tryParse(imageUrl!);
      final bgParam = uri?.queryParameters['bg'];
      resolvedBg = _getBgColor(context, bgParam);
    } else if (imageUrl == null || imageUrl!.isEmpty) {
      // Derive a deterministic color from the initials so every user gets a
      // distinct, consistent avatar background instead of the same neutral grey.
      resolvedBg = _deterministicColor(initials ?? '');
    } else {
      resolvedBg = AppTokens.elevatedFor(context);
    }

    final avatarContainer = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: resolvedBg,
        shape: BoxShape.circle,
        boxShadow:
            statusColor == null ? null : AppTokens.glow(statusColor!, 16),
      ),
      child: _avatarChild(context, resolvedBg),
    );

    if (statusColor == null) return avatarContainer;

    final badgeSize = size * 0.28;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatarContainer,
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
              border: Border.all(color: AppTokens.cardFor(context), width: 2),
              boxShadow: AppTokens.glow(statusColor!, 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _avatarChild(BuildContext context, Color bg) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      final isAsset = imageUrl!.startsWith('assets/');
      if (isAsset) {
        final uri = Uri.tryParse(imageUrl!);
        final path = uri?.path ?? imageUrl!;
        return Padding(
          padding: EdgeInsets.all(size * 0.12),
          child: Image.asset(
            path,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => _buildFallback(context),
          ),
        );
      }

      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallback(context),
        ),
      );
    }
    if (initials != null && initials!.isNotEmpty) {
      // Always render initials in white — the deterministic bg is dark enough
      // to ensure legibility.
      return Center(
        child: Text(
          initials!.toUpperCase(),
          style: AppTokens.label.copyWith(
            color: Colors.white,
            fontSize: size * 0.36,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }
    return _buildFallback(context);
  }

  Widget _buildFallback(BuildContext context) {
    return Center(
      child: Icon(
        fallbackIcon ?? Icons.person_rounded,
        size: size * 0.5,
        color: Colors.white70,
      ),
    );
  }
}
