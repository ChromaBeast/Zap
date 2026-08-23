import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/state/zap.dart';

class FilePreviewActionBar extends StatelessWidget {
  final TransferHistoryTableData item;

  const FilePreviewActionBar({
    super.key,
    required this.item,
  });

  Future<void> _handleOpen() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error('File path is invalid');
      return;
    }
    try {
      final opened = await HistoryFileActionsService().openPath(path);
      if (!opened) {
        AppToast.error('Could not open file');
      }
    } catch (e) {
      AppToast.error('Failed to open file', detail: e.toString());
    }
  }

  Future<void> _handleShare() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error('File path is invalid');
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(files: <XFile>[XFile(path)]),
      );
    } catch (e) {
      AppToast.error('Could not share file', detail: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTokens.raisedDark : AppTokens.raised;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: cardBg.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTokens.signalBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _handleOpen,
                icon: const Icon(Icons.open_in_new_rounded, size: 20),
                label: const Text(
                  'Open in...',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            IconButton.filledTonal(
              style: IconButton.styleFrom(
                padding: const EdgeInsets.all(14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _handleShare,
              icon: const Icon(Icons.share_rounded, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Zap.toNamed(AppRoutes.fileDetails, arguments: item);
                },
                icon: const Text(
                  'Details',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                label: const Icon(Icons.arrow_forward_rounded, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

