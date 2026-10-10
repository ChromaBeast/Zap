import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppCopy.text('ui603ef3f7'),
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: () => DataStorageSheet.show(),
                child: Text(
                  AppCopy.text('ui6a180d15'),
                  style: AppTokens.label.copyWith(
                    color: AppTokens.signalBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Text(
            AppCopy.text('uif8c2e14f', [
              (FileSizeFormatter.format(totalBytes)).toString(),
              (totalFiles).toString()
            ]),
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Divider(color: AppTokens.borderFor(context)),
          const SizedBox(height: AppTokens.space12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildCompactStat(
                context,
                icon: Icons.people_outline_rounded,
                count: friendCount,
                label: AppCopy.text('ui63cc7b7a'),
              ),
              Container(
                width: 1,
                height: 24,
                color: AppTokens.borderFor(context),
              ),
              _buildCompactStat(
                context,
                icon: Icons.devices_rounded,
                count: deviceCount,
                label: AppCopy.text('ui27acf320'),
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
        Icon(icon, size: 18, color: AppTokens.mutedTextFor(context)),
        const SizedBox(width: 8),
        Text(
          '$count',
          style: AppTokens.titleMd.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}
