import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final Color? statusColor;
  final IconData? fallbackIcon;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 48,
    this.statusColor,
    this.fallbackIcon,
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
    Color bgColor = AppTokens.elevatedFor(context);
    final isAsset = imageUrl?.startsWith('assets/') == true;
    if (isAsset) {
      final uri = Uri.tryParse(imageUrl!);
      final bgParam = uri?.queryParameters['bg'];
      bgColor = _getBgColor(context, bgParam);
    }

    final avatarContainer = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        boxShadow:
            statusColor == null ? null : AppTokens.glow(statusColor!, 16),
      ),
      child: _avatarChild(context),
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

  Widget _avatarChild(BuildContext context) {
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
      return Center(
        child: Text(
          initials!.toUpperCase(),
          style: AppTokens.label.copyWith(
            color: AppTokens.textFor(context),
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
        color: AppTokens.mutedTextFor(context),
      ),
    );
  }
}
