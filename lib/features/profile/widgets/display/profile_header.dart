import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
                  colors: [ZapTokens.signalBlue, ZapTokens.signalPurple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 1.0],
                  transform: GradientRotation(160 * 3.14159 / 180),
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(ZapTokens.radiusLg),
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
                        padding: const EdgeInsets.all(ZapTokens.space4),
                        decoration: BoxDecoration(
                          color: ZapTokens.cardFor(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: ZapTokens.borderFor(context),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: ZapTokens.signalBlue,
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
          style: ZapTokens.displayMd.copyWith(
            color: ZapTokens.textFor(context),
            fontSize: 22,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: ZapTokens.space4),
        Text(
          email,
          style: ZapTokens.bodyMd.copyWith(
            color: ZapTokens.mutedTextFor(context),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: ZapTokens.space16),
        // Online status Chip and Show QR row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const ZapChip(
              label: 'Online',
              isSelected: true,
              icon: Icons.circle,
            ),
            const SizedBox(width: ZapTokens.space8),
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
