import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_avatar.dart';
import 'package:zap/core/widgets/app_chip.dart';
import 'package:zap/core/widgets/app_button.dart';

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
    final initials = name
        .trim()
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .take(2)
        .join();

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
                  colors: [AppTokens.signalBlue, AppTokens.signalPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 1.0],
                  transform: GradientRotation(160 * 3.14159 / 180),
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppTokens.radiusLg),
                ),
              ),
            ),
            // Centered AppAvatar overlaying the banner
            Positioned(
              bottom: -40,
              child: Stack(
                children: [
                  AppAvatar(
                    initials: initials.isNotEmpty ? initials : 'Z',
                    size: 80,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.all(AppTokens.space4),
                        decoration: BoxDecoration(
                          color: AppTokens.cardFor(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTokens.borderFor(context),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: AppTokens.signalBlue,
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
          style: AppTokens.displayMd.copyWith(
            color: AppTokens.textFor(context),
            fontSize: 22,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          email,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppTokens.space16),
        // Online status Chip and Show QR row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppChip(
              label: AppCopy.text('uibc3b88aa'),
              isSelected: true,
              icon: Icons.circle,
            ),
            const SizedBox(width: AppTokens.space8),
            AppButton(
              label: AppCopy.text('ui31c91431'),
              variant: AppButtonVariant.secondary,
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
