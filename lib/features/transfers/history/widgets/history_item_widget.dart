import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_haptics.dart';
import 'package:zap/core/widgets/app_confirm_sheet.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_file_icon.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget_parts.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/utils/file_type_utils.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/widgets/file_preview_context_menu.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

enum _HistoryItemAction {
  details,
  open,
  reveal,
  resend,
  remove,
  deleteFile,
  select,
}

class HistoryItemWidget extends StatelessWidget {
  final TransferHistoryTableData item;

  /// Desktop split view: when set, tapping selects the row for the detail
  /// pane instead of opening the file.
  final ValueChanged<TransferHistoryTableData>? onSelect;
  final bool highlighted;

  const HistoryItemWidget({
    super.key,
    required this.item,
    this.onSelect,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final metadata = controller.metadataFor(item);
    final presentation =
        historyStatusPresentationForEntry(item, metadata: metadata);
    final hasFile = item.filePath?.isNotEmpty == true;
    final subtitleColor = AppTokens.mutedTextFor(context);
    final bulk = controller.bulkState.value;
    final selected = bulk.ids.contains(item.id);

    final tinted = selected || highlighted;

    // Flat row: the grouped section card (mobile) or the list pane (desktop)
    // supplies the surface; selection shows as an accent tint.
    return Material(
      color: tinted ? HistoryTone.info.tint(context) : Colors.transparent,
      borderRadius:
          onSelect != null ? BorderRadius.circular(AppTokens.r16) : null,
      clipBehavior: onSelect != null ? Clip.antiAlias : Clip.none,
      child: InkWell(
        onTap: () => _handleTap(context, controller, bulk),
        onLongPress: () {
          AppHaptics.fire(AppHapticTier.medium);
          if (bulk.enabled) {
            controller.toggleBulkEntry(item.id);
          } else {
            FilePreviewContextMenu.show(context, item, controller);
          }
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(bulk.enabled ? 6 : 14, 12, 4, 12),
          child: Row(
            children: [
              if (bulk.enabled)
                HistorySelectCheckbox(
                  value: selected,
                  onChanged: () => controller.toggleBulkEntry(item.id),
                ),
              HistoryFileIcon(item: item),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: HistoryItemText(
                  item: item,
                  peerName: controller.peerLabelFor(item.userOrDeviceName),
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              HistoryItemTrailing(
                sizeBytes: item.fileSize,
                statusLabel: presentation.isProblem ? presentation.label : null,
                tone: historyToneForColor(presentation.color),
              ),
              if (!bulk.enabled)
                PopupMenuButton<_HistoryItemAction>(
                  tooltip: AppCopy.text('ui3074e04b'),
                  padding: EdgeInsets.zero,
                  iconSize: 20,
                  constraints: const BoxConstraints(minWidth: 180),
                  icon: Icon(LucideIcons.ellipsis_vertical, color: subtitleColor),
                  color: AppTokens.elevatedSurfaceFor(context),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTokens.r16),
                    side: BorderSide(color: AppTokens.subtleBorderFor(context)),
                  ),
                  onSelected: (action) =>
                      _handleAction(context, controller, action),
                  itemBuilder: (context) => _buildMenuItems(hasFile),
                )
              else
                const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTap(
      BuildContext context, HistoryFeatureState controller, dynamic bulk) {
    if (bulk.enabled) {
      controller.toggleBulkEntry(item.id);
      return;
    }
    if (onSelect != null) {
      onSelect!(item);
      return;
    }
    FileTypeUtils.handleTap(item, controller);
  }

  List<PopupMenuEntry<_HistoryItemAction>> _buildMenuItems(bool hasFile) {
    return [
      PopupMenuItem(
        value: _HistoryItemAction.details,
        child: Text(AppCopy.text('uiec24245')),
      ),
      if (hasFile) ...[
        PopupMenuItem(
            value: _HistoryItemAction.open,
            child: Text(AppCopy.text('ui538b10e9'))),
        PopupMenuItem(
            value: _HistoryItemAction.reveal,
            child: Text(AppCopy.text('uibba2a3f0'))),
        PopupMenuItem(
            value: _HistoryItemAction.resend,
            child: Text(AppCopy.text('ui121c8c1e'))),
      ],
      PopupMenuItem(
        value: _HistoryItemAction.select,
        child: Text(AppCopy.text('uiSelect')),
      ),
      PopupMenuItem(
        value: _HistoryItemAction.remove,
        child: Text(AppCopy.text('ui5f9ef9c3')),
      ),
      if (hasFile)
        PopupMenuItem(
          value: _HistoryItemAction.deleteFile,
          child: Text(AppCopy.text('ui5797ea6a')),
        ),
    ];
  }

  Future<void> _handleAction(
    BuildContext context,
    HistoryFeatureState controller,
    _HistoryItemAction action,
  ) async {
    switch (action) {
      case _HistoryItemAction.details:
        Zap.toNamed(AppRoutes.fileDetails, arguments: item);
        return;
      case _HistoryItemAction.open:
        await controller.openEntry(item);
        return;
      case _HistoryItemAction.reveal:
        await controller.revealEntry(item);
        return;
      case _HistoryItemAction.resend:
        await controller.resendEntry(item);
        return;
      case _HistoryItemAction.select:
        controller.toggleBulkSelectionMode(true);
        controller.toggleBulkEntry(item.id);
        return;
      case _HistoryItemAction.remove:
        await controller.removeEntry(item);
        return;
      case _HistoryItemAction.deleteFile:
        // Fix C1: deleting the local file is irreversible, so confirm first.
        await AppConfirmSheet.show<void>(
          context: context,
          title: AppCopy.text('uic8612678'),
          body: AppCopy.text('uiea033631', [(item.fileName).toString()]),
          confirmLabel: AppCopy.text('ui5797ea6a'),
          destructive: true,
          onConfirm: () => controller.removeEntry(item, deleteFile: true),
        );
        return;
    }
  }
}
