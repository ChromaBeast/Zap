import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';

class TransferProgressItem extends StatelessWidget {
  final Map<String, dynamic> transfer;

  const TransferProgressItem({
    super.key,
    required this.transfer,
  });

  @override
  Widget build(BuildContext context) {
    // If it's an RxMap, Obx will track internal changes.
    // If not, it will just show the initial state.
    Widget content() {
      final double progress = transfer['progress'] ?? 0.0;
      final String fileName = transfer['fileName'] ?? 'Unknown File';
      final String status = transfer['status'] ?? 'Unknown';
      final bool isDownload = transfer['isDownload'] ?? true;

      return AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  isDownload ? Icons.file_download : Icons.file_upload,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        status,
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.withValues(alpha: 0.1),
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.lock_outline, size: 12, color: Colors.green),
                SizedBox(width: 4),
                Text(
                  'End-to-End Encrypted',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.green,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      );
    }

    if (transfer is RxMap) {
      return Obx(() => content());
    }
    return content();
  }
}
