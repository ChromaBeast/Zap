import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/widgets/app_confirm_sheet.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_file_icon.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget_parts.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/utils/file_type_utils.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/history/widgets/file_preview_context_menu.dart';

enum _HistoryItemAction {
  details,
  open,
  reveal,
  resend,
  remove,
  deleteFile,
}

class HistoryItemWidget extends StatelessWidget {
  final TransferHistoryTableData item;

  const HistoryItemWidget({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final metadata = controller.metadataFor(item);
    final presentation =
        historyStatusPresentationForEntry(item, metadata: metadata);
    final hasFile = item.filePath?.isNotEmpty == true;
    final cardColor = Theme.of(context).cardColor;
    final borderColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final statusColor = presentation.color;
    final statusText = presentation.label;
    final bulk = controller.bulkState.value;
    final selected = bulk.ids.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _handleTap(context, controller, bulk),
          onLongPress: () {
            HapticFeedback.mediumImpact();
            if (bulk.enabled) {
              controller.toggleBulkEntry(item.id);
            } else {
              FilePreviewContextMenu.show(context, item, controller);
            }
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HistoryFileIcon(item: item),
                const SizedBox(width: 14),
                Expanded(
                  child: HistoryItemText(item: item),
                ),
                const SizedBox(width: 12),
                HistoryItemMeta(
                  item: item,
                  statusColor: statusColor,
                  statusText: statusText,
                ),
                const SizedBox(width: 4),
                if (bulk.enabled)
                  Checkbox(
                    value: selected,
                    onChanged: (_) => controller.toggleBulkEntry(item.id),
                  )
                else
                  PopupMenuButton<_HistoryItemAction>(
                    tooltip: AppCopy.text('ui3074e04b'),
                    icon: Icon(Icons.more_horiz_rounded, color: subtitleColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    onSelected: (action) =>
                        _handleAction(context, controller, action),
                    itemBuilder: (context) => _buildMenuItems(hasFile),
                  ),
              ],
            ),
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
        value: _HistoryItemAction.remove,
        child: Text(AppCopy.text('ui5f9ef9c3')),
      ),
      if (hasFile)
        PopupMenuItem(
          value: _HistoryItemAction.deleteFile,
          child: Text(AppCopy.text('uiade3b28d')),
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
