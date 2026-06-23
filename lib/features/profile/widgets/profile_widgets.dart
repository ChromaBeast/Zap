import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class ProfileHero extends StatelessWidget {
  final String name;
  final String username;
  final String? imageUrl;
  final VoidCallback onEdit;
  final VoidCallback onSettings;

  const ProfileHero({
    super.key,
    required this.name,
    required this.username,
    required this.imageUrl,
    required this.onEdit,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          right: 0,
          top: 0,
          child: ZapIconButton(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onTap: onSettings,
          ),
        ),
        Column(
          children: [
            Center(
              child: ZapAvatar(
                imageUrl: imageUrl,
                initials: initialsFor(name),
                size: 96,
                statusColor: ZapTokens.signalGreen,
              ),
            ),
            const SizedBox(height: ZapTokens.space16),
            Text(
              name,
              textAlign: TextAlign.center,
              style: ZapTokens.displayLg.copyWith(
                color: ZapTokens.textFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space4),
            Text(
              '@$username',
              textAlign: TextAlign.center,
              style: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: ZapTokens.space16),
            ZapButton(
              label: 'Edit Profile',
              variant: ZapButtonVariant.ghost,
              size: ZapButtonSize.sm,
              onTap: onEdit,
            ),
          ],
        ),
      ],
    );
  }
}

class StatsRow extends StatelessWidget {
  final int transfers;
  final int friends;
  final int devices;

  const StatsRow({
    super.key,
    required this.transfers,
    required this.friends,
    required this.devices,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ZapStatCard(
            value: '$transfers',
            label: 'Transfers',
            color: ZapTokens.signalBlue,
          ),
        ),
        const SizedBox(width: ZapTokens.space12),
        Expanded(
          child: ZapStatCard(
            value: '$friends',
            label: 'Friends',
            color: ZapTokens.signalPurple,
          ),
        ),
        const SizedBox(width: ZapTokens.space12),
        Expanded(
          child: ZapStatCard(
            value: '$devices',
            label: 'Devices',
            color: ZapTokens.signalGreen,
          ),
        ),
      ],
    );
  }
}


String initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .toList(growable: false);
  if (parts.isEmpty) return 'Z';
  return parts.map((part) => part[0]).join();
}
