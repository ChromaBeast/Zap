import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_button.dart';

class ProfileHeader extends StatelessWidget {
  final String? uid;
  final String name;
  final String email;
  final VoidCallback onEdit;
  final VoidCallback onShowQr;

  const ProfileHeader({
    super.key,
    required this.uid,
    required this.name,
    required this.email,
    required this.onEdit,
    required this.onShowQr,
  });

  @override
  Widget build(BuildContext context) {
    final initials = name.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join();

    return Column(
      children: [
        // Full-bleed gradient banner
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 140,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 1.0],
                  transform: GradientRotation(160 * 3.14159 / 180),
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppRadius.radiusLg),
                ),
              ),
            ),
            // Centered ZapAvatar overlaying the banner
            Positioned(
              bottom: -40,
              child: Stack(
                children: [
                  ZapAvatar(
                    initials: initials.isNotEmpty ? initials : 'Z',
                    size: 80,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: AppColors.getSurface(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.getBorder(context),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 50),
        // Name, Username & Email
        Text(
          name,
          style: AppTextStyles.titleLarge.copyWith(
            color: AppColors.getTextPrimary(context),
            fontSize: 22,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          email,
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.getTextSecondary(context),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        // Online status Chip and Show QR row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ZapChip(
              label: 'Online',
              isSelected: true,
              icon: Icons.circle,
            ),
            const SizedBox(width: AppSpacing.sm),
            ZapButton(
              label: 'Show My QR',
              variant: ZapButtonVariant.secondary,
              compact: true,
              icon: Icons.qr_code_rounded,
              onTap: onShowQr,
            ),
          ],
        ),
      ],
    );
  }
}
