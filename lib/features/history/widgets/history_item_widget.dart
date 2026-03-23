import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/features/history/widgets/history_item_widget_parts.dart';

enum _HistoryItemAction {
  open,
  reveal,
  share,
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
    final controller = Get.find<HistoryController>();
    final isSuccess = item.status == 'completed';
    final isFailed = item.status == 'failed';
    final hasFile = item.filePath?.isNotEmpty == true;
    final cardColor = Theme.of(context).cardColor;
    final borderColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.12);
    final statusColor = isSuccess
        ? Colors.green
        : (isFailed ? AppTheme.errorColor : AppTheme.primaryColor);
    final statusText =
        isSuccess ? 'Completed' : (isFailed ? 'Failed' : 'In progress');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: hasFile ? () => controller.openEntry(item) : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              HistoryDirectionIcon(item: item, iconBg: iconBg),
              const SizedBox(width: 12),
              Expanded(
                child: HistoryItemText(
                  item: item,
                  subtitleColor: subtitleColor,
                ),
              ),
              HistoryItemMeta(
                item: item,
                statusColor: statusColor,
                statusText: statusText,
              ),
              PopupMenuButton<_HistoryItemAction>(
                onSelected: (action) => _handleAction(controller, action),
                itemBuilder: (context) => [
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
                      value: _HistoryItemAction.share,
                      child: Text('Share Again'),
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
    HistoryController controller,
    _HistoryItemAction action,
  ) async {
    switch (action) {
      case _HistoryItemAction.open:
        await controller.openEntry(item);
        return;
      case _HistoryItemAction.reveal:
        await controller.revealEntry(item);
        return;
      case _HistoryItemAction.share:
        await controller.shareEntry(item);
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
