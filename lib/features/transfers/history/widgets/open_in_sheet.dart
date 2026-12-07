import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

class OpenInSheet extends StatelessWidget {
  final TransferHistoryTableData item;

  /// Enables the Remove / Delete rows; omitted where history is not in scope.
  final HistoryFeatureState? controller;

  const OpenInSheet({
    super.key,
    required this.item,
    this.controller,
  });

  static void show(TransferHistoryTableData item,
      {HistoryFeatureState? controller}) {
    Zap.bottomSheet(
      OpenInSheet(item: item, controller: controller),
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
      AppToast.error(AppCopy.text('ui8d6d2c2f'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
      AppToast.error(AppCopy.text('ui59caa9be'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    }
  }

  Future<void> _handleReveal() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error(AppCopy.text('ui500bcacd'));
      return;
    }
    await HistoryFileActionsService().revealPath(path);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await Zap.dialog<bool>(
      AppConfirmDialog(
        icon: LucideIcons.trash,
        title: Text(AppCopy.text('uiade3b28d')),
        primaryLabel: AppCopy.text('ui5797ea6a'),
        primaryDestructive: true,
        onPrimary: () => Zap.back(result: true),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(result: false),
      ),
    );
    if (confirmed == true) {
      await controller?.removeEntry(item, deleteFile: true);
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
            _OpenInHeader(
              ext: ext,
              item: item,
            ),
            const SizedBox(height: AppTokens.space16),
            _SheetAction(
              icon: LucideIcons.arrow_up_right,
              subtitle: AppCopy.translate('Open with the default app'),
              label: AppCopy.text('uid485938d'),
              onTap: () {
                Zap.back();
                _handleOpen();
              },
            ),
            _SheetAction(
              icon: LucideIcons.share_2,
              subtitle: AppCopy.translate('Send with another app'),
              label: AppCopy.text('ui1236df3e'),
              onTap: () {
                Zap.back();
                _handleShare();
              },
            ),
            _SheetAction(
              icon: LucideIcons.folder_open,
              subtitle: AppCopy.translate('Show in folder'),
              label: AppCopy.translate('Reveal'),
              onTap: () {
                Zap.back();
                _handleReveal();
              },
            ),
            _SheetAction(
              icon: LucideIcons.info,
              subtitle: AppCopy.translate('File & Transfer Details'),
              label: AppCopy.text('ui136a35ae'),
              onTap: () {
                Zap.back();
                Zap.toNamed(AppRoutes.fileDetails, arguments: item);
              },
            ),
            if (controller != null) ...[
              _SheetAction(
                icon: LucideIcons.archive,
                label: AppCopy.text('ui5f9ef9c3'),
                onTap: () {
                  Zap.back();
                  controller!.removeEntry(item);
                },
              ),
              _SheetAction(
                icon: LucideIcons.trash,
                label: AppCopy.text('uiade3b28d'),
                danger: true,
                onTap: () {
                  Zap.back();
                  _confirmDelete();
                },
              ),
            ],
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
    this.subtitle,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool danger;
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
                color: danger
                    ? AppTokens.dangerFor(context).withValues(alpha: 0.12)
                    : AppTokens.elevatedFor(context),
                borderRadius: BorderRadius.circular(AppTokens.r12),
              ),
              child: Icon(icon,
                  size: 20,
                  color: danger
                      ? AppTokens.dangerFor(context)
                      : AppTokens.textFor(context)),
            ),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTokens.titleMd.copyWith(
                      color: danger
                          ? AppTokens.dangerFor(context)
                          : AppTokens.textFor(context),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpenInHeader extends StatelessWidget {
  const _OpenInHeader({
    required this.ext,
    required this.item,
  });

  final String ext;
  final TransferHistoryTableData item;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
