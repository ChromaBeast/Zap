import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/state/zap.dart';

class OpenInSheet extends StatelessWidget {
  final TransferHistoryTableData item;

  const OpenInSheet({
    super.key,
    required this.item,
  });

  static void show(TransferHistoryTableData item) {
    Zap.bottomSheet(
      OpenInSheet(item: item),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Future<void> _handleOpen() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error(AppCopy.text('ui500bcacd'));
      return;
    }
    try {
      final opened = await HistoryFileActionsService().openPath(path);
      if (!opened) {
        AppToast.error(AppCopy.text('ui1acb7a85'));
      }
    } catch (e) {
      AppToast.error(AppCopy.text('ui8d6d2c2f'), detail: e.toString());
    }
  }

  Future<void> _handleShare() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error(AppCopy.text('ui500bcacd'));
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(files: <XFile>[XFile(path)]),
      );
    } catch (e) {
      AppToast.error(AppCopy.text('ui59caa9be'), detail: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = item.fileName.split('.').last.toUpperCase();

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BottomSheetDragHandle(),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTokens.signalBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.insert_drive_file_outlined,
                color: AppTokens.signalBlue,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              item.fileName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              AppCopy.text('uiece34790', [
                (FileSizeFormatter.format(item.fileSize)).toString(),
                (ext).toString()
              ]),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 28),
            AppButton(
                onTap: () {
                  Zap.back();
                  _handleOpen();
                },
                icon: Icons.open_in_new_rounded,
                label: AppCopy.text('uid485938d'),
                variant: AppButtonVariant.primary,
                fullWidth: true),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: AppButton(
                        onTap: () {
                          Zap.back();
                          _handleShare();
                        },
                        icon: Icons.share_rounded,
                        label: AppCopy.text('ui1236df3e'),
                        variant: AppButtonVariant.secondary)),
                const SizedBox(width: 12),
                Expanded(
                    child: AppButton(
                        onTap: () {
                          Zap.back();
                          Zap.toNamed(AppRoutes.fileDetails, arguments: item);
                        },
                        icon: Icons.info_outline_rounded,
                        label: AppCopy.text('ui136a35ae'),
                        variant: AppButtonVariant.secondary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
