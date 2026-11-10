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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppCopy.text('ui603ef3f7'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTokens.titleLg.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              GestureDetector(
                onTap: () => DataStorageSheet.show(),
                child: Text(
                  AppCopy.text('ui6a180d15'),
                  style: AppTokens.titleMd.copyWith(
                    fontSize: 13,
                    color: AppTokens.accentFor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space4),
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
          Container(height: 1, color: AppTokens.subtleBorderFor(context)),
          const SizedBox(height: AppTokens.space16),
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
                color: AppTokens.subtleBorderFor(context),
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
