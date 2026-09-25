import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/core/widgets/widgets.dart';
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
              child: AppButton(
                onTap: _handleOpen,
                icon: Icons.open_in_new_rounded,
                label: 'Open in…',
                variant: AppButtonVariant.primary,
              ),
            ),
            const SizedBox(width: 12),
            AppIconButton(
              icon: Icons.share_rounded,
              iconSize: 20,
              onTap: _handleShare,
              tooltip: 'Share',
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                onTap: () {
                  Zap.toNamed(AppRoutes.fileDetails, arguments: item);
                },
                icon: Icons.arrow_forward_rounded,
                label: 'Details',
                variant: AppButtonVariant.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

