import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
    final theme = Theme.of(context);

    return Stack(
      children: [
        Positioned(
          right: 0,
          top: 0,
          child: Container(
            decoration: BoxDecoration(
              color: theme.cardColor.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.settings_outlined),
              color: AppTokens.textFor(context),
              iconSize: 22,
              onPressed: onSettings,
              tooltip: 'Settings',
            ),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 12),
            Center(
              child: AppAvatar(
                imageUrl: imageUrl,
                initials: initialsFor(name),
                size: 104,
                statusColor: AppTokens.signalGreen,
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            Text(
              name,
              textAlign: TextAlign.center,
              style: AppTokens.displayLg.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '@$username',
              textAlign: TextAlign.center,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onEdit,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              ),
              child: Text(
                'Edit profile',
                style: AppTokens.bodyMd.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
          child: AppStatCard(
            value: '$transfers',
            label: 'Transfers',
            color: AppTokens.signalBlue,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: AppStatCard(
            value: '$friends',
            label: 'Friends',
            color: AppTokens.signalPurple,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: AppStatCard(
            value: '$devices',
            label: 'Devices',
            color: AppTokens.signalGreen,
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
