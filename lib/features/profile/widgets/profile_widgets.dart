import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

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

class StorageCard extends StatelessWidget {
  final int totalBytes;
  final int totalFiles;

  const StorageCard({
    super.key,
    required this.totalBytes,
    required this.totalFiles,
  });

  @override
  Widget build(BuildContext context) {
    const totalStorage = 128.0 * 1024.0 * 1024.0 * 1024.0;
    final usedStorage = 64.0 * 1024.0 * 1024.0 * 1024.0 + totalBytes;
    final progress = (usedStorage / totalStorage).clamp(0.0, 1.0);
    final freeStorage = totalStorage - usedStorage;
    final isAmber = progress > 0.8;
    final signal = progress > 0.9
        ? ZapTokens.signalRose
        : progress > 0.8
            ? ZapTokens.signalAmber
            : ZapTokens.signalBlue;

    return ZapCard(
      glow: isAmber ? ZapTokens.signalAmber : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Storage',
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ),
              ZapButton(
                label: 'Manage Files',
                variant: ZapButtonVariant.ghost,
                size: ZapButtonSize.sm,
                onTap: () => DataStorageSheet.show(),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space12),
          ZapProgressBar(value: progress, color: signal),
          const SizedBox(height: ZapTokens.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Used ${FileSizeFormatter.format(usedStorage.toInt())}',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
              Text(
                'Free ${FileSizeFormatter.format(freeStorage.toInt())}',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space12),
          Text(
            'Zap moved ${FileSizeFormatter.format(totalBytes)} across $totalFiles transfers.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
        ],
      ),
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
