import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_progress_bar.dart';
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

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
    // Mock device storage representation
    const double totalStorage = 128.0 * 1024.0 * 1024.0 * 1024.0; // 128 GB
    final double usedStorage =
        64.0 * 1024.0 * 1024.0 * 1024.0 + totalBytes; // 64 GB + moved bytes
    final double progress = usedStorage / totalStorage;
    final double freeStorage = totalStorage - usedStorage;

    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Device Storage',
                style: ZapTokens.titleMd.copyWith(
                  color: ZapTokens.textFor(context),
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
          const SizedBox(height: ZapTokens.space8),
          ZapProgressBar(value: progress),
          const SizedBox(height: ZapTokens.space8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Used: ${FileSizeFormatter.format(usedStorage.toInt())}',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
              Text(
                'Free: ${FileSizeFormatter.format(freeStorage.toInt())}',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space16),
          Text(
            'Zap moved ${FileSizeFormatter.format(totalBytes)} across $totalFiles transfers',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
