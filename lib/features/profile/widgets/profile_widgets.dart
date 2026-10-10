import 'package:zap/l10n/app_copy.dart';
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
          child: AppIconButton(
            icon: Icons.settings_outlined,
            color: AppTokens.textFor(context),
            iconSize: 22,
            backgroundColor: theme.cardColor.withValues(alpha: 0.5),
            onTap: onSettings,
            tooltip: AppCopy.text('ui4b058728'),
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
            AppButton(
              label: AppCopy.text('ui6c31e08c'),
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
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
          child: AppStatCard(
            value: '$transfers',
            label: AppCopy.text('ui58fd874f'),
            color: AppTokens.signalBlue,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: AppStatCard(
            value: '$friends',
            label: AppCopy.text('ui63cc7b7a'),
            color: AppTokens.signalPurple,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: AppStatCard(
            value: '$devices',
            label: AppCopy.text('ui27acf320'),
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
