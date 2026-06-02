import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget_parts.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';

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
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.12);
    final statusColor = presentation.color;
    final statusText = presentation.label;
    final bulk = controller.bulkState.value;
    final selected = bulk.ids.contains(item.id);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          if (bulk.enabled) {
            controller.toggleBulkEntry(item.id);
            return;
          }
          TransferProofSheet.showForEntry(item, controller);
        },
        onLongPress: () {
          if (!bulk.enabled) {
            controller.toggleBulkSelectionMode(true);
          }
          controller.toggleBulkEntry(item.id);
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HistoryDirectionIcon(item: item, iconBg: iconBg),
              const SizedBox(width: 12),
              Expanded(
                child: HistoryItemText(
                  item: item,
                  subtitleColor: subtitleColor,
                ),
              ),
              if (bulk.enabled)
                Checkbox(
                  value: selected,
                  onChanged: (_) => controller.toggleBulkEntry(item.id),
                ),
              HistoryItemMeta(
                item: item,
                statusColor: statusColor,
                statusText: statusText,
              ),
              const SizedBox(width: 2),
              if (!bulk.enabled)
                PopupMenuButton<_HistoryItemAction>(
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    color: subtitleColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  onSelected: (action) => _handleAction(controller, action),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: _HistoryItemAction.details,
                      child: Text('Details'),
                    ),
                    if (hasFile)
                      const PopupMenuItem(
                        value: _HistoryItemAction.open,
                        child: Text('Open'),
                      ),
                    if (hasFile)
                      const PopupMenuItem(
                        value: _HistoryItemAction.reveal,
                        child: Text('Reveal'),
                      ),
                    if (hasFile)
                      const PopupMenuItem(
                        value: _HistoryItemAction.resend,
                        child: Text('Resend'),
                      ),
                    const PopupMenuItem(
                      value: _HistoryItemAction.remove,
                      child: Text('Remove from history'),
                    ),
                    if (hasFile)
                      const PopupMenuItem(
                        value: _HistoryItemAction.deleteFile,
                        child: Text('Delete file and history'),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(
    HistoryFeatureState controller,
    _HistoryItemAction action,
  ) async {
    switch (action) {
      case _HistoryItemAction.details:
        TransferProofSheet.showForEntry(item, controller);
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
        await controller.removeEntry(item, deleteFile: true);
        return;
    }
  }
}
