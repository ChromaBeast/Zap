import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class ZapAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initials;
  final double size;
  final Color? statusColor;
  final IconData? fallbackIcon;

  const ZapAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 48,
    this.statusColor,
    this.fallbackIcon,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatarChild;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      avatarChild = ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildFallback(context),
        ),
      );
    } else if (initials != null && initials!.isNotEmpty) {
      avatarChild = Center(
        child: Text(
          initials!.toUpperCase(),
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.primary,
            fontSize: size * 0.4,
          ),
        ),
      );
    } else {
      avatarChild = _buildFallback(context);
    }

    final avatarContainer = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.15),
          width: 1,
        ),
      ),
      child: avatarChild,
    );

    if (statusColor == null) {
      return avatarContainer;
    }

    final badgeSize = size * 0.28;
    return Stack(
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
              border: Border.all(
                color: Theme.of(context).cardColor,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallback(BuildContext context) {
    return Center(
      child: Icon(
        fallbackIcon ?? Icons.person_rounded,
        size: size * 0.5,
        color: AppColors.primary,
      ),
    );
  }
}
