import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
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
    final ext = item.fileName.split('.').last.toUpperCase();

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppTokens.elevatedSurfaceFor(context),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppTokens.r28)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BottomSheetDragHandle(),
            const SizedBox(height: 8),
            const SizedBox(height: AppTokens.space8),
            Row(
              children: [
                const HistoryIconTile(
                  icon: Icons.insert_drive_file_outlined,
                  tone: HistoryTone.info,
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.titleLg.copyWith(
                          color: AppTokens.textFor(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppCopy.text('uiece34790', [
                          (FileSizeFormatter.format(item.fileSize)).toString(),
                          (ext).toString()
                        ]),
                        style: AppTokens.bodyMd.copyWith(
                          color: AppTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            _SheetAction(
              icon: Icons.north_east_rounded,
              label: AppCopy.text('uid485938d'),
              onTap: () {
                Zap.back();
                _handleOpen();
              },
            ),
            _SheetAction(
              icon: Icons.share_outlined,
              label: AppCopy.text('ui1236df3e'),
              onTap: () {
                Zap.back();
                _handleShare();
              },
            ),
            _SheetAction(
              icon: Icons.info_outline_rounded,
              label: AppCopy.text('ui136a35ae'),
              onTap: () {
                Zap.back();
                Zap.toNamed(AppRoutes.fileDetails, arguments: item);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Action row: 40 raised tile + Title M label.
class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppTokens.r16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTokens.elevatedFor(context),
                borderRadius: BorderRadius.circular(AppTokens.r12),
              ),
              child: Icon(icon, size: 20, color: AppTokens.textFor(context)),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Text(
                label,
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
