import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

class StorageCard extends StatelessWidget {
  final int totalBytes;
  final int totalFiles;
  final int friendCount;
  final int deviceCount;

  const StorageCard({
    super.key,
    required this.totalBytes,
    required this.totalFiles,
    required this.friendCount,
    required this.deviceCount,
  });

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Activity & Storage',
                style: ZapTokens.titleMd.copyWith(
                  color: ZapTokens.textFor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => DataStorageSheet.show(),
                child: Text(
                  'Manage Files',
                  style: ZapTokens.label.copyWith(
                    color: ZapTokens.signalBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space12),
          Text(
            'Zap moved ${FileSizeFormatter.format(totalBytes)} across $totalFiles transfers.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          Divider(color: ZapTokens.borderFor(context)),
          const SizedBox(height: ZapTokens.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCompactStat(
                context,
                icon: Icons.people_outline_rounded,
                count: friendCount,
                label: 'Friends',
              ),
              Container(
                width: 1,
                height: 24,
                color: ZapTokens.borderFor(context),
              ),
              _buildCompactStat(
                context,
                icon: Icons.devices_rounded,
                count: deviceCount,
                label: 'Devices',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStat(
    BuildContext context, {
    required IconData icon,
    required int count,
    required String label,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: ZapTokens.mutedTextFor(context)),
        const SizedBox(width: 8),
        Text(
          '$count',
          style: ZapTokens.titleMd.copyWith(
            fontWeight: FontWeight.bold,
            color: ZapTokens.textFor(context),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: ZapTokens.bodyMd.copyWith(
            color: ZapTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}
