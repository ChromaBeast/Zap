import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

/// A compact transfer list with the selected transfer's actions and metrics.
class ActiveTransfersDesktopSplit extends StatefulWidget {
  const ActiveTransfersDesktopSplit({super.key, required this.transfers});

  final List<ActiveTransfer> transfers;

  @override
  State<ActiveTransfersDesktopSplit> createState() =>
      _ActiveTransfersDesktopSplitState();
}

class _ActiveTransfersDesktopSplitState
    extends State<ActiveTransfersDesktopSplit> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final selected = widget.transfers.firstWhere(
      (transfer) => transfer.id == _selectedId,
      orElse: () => widget.transfers.first,
    );
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 220,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final transfer in widget.transfers)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppTokens.space8),
                  child: _transferRow(
                    transfer: transfer,
                    selected: transfer.id == selected.id,
                    colors: colors,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: TransferProgressItem(
            key: ValueKey('selected_${selected.id}'),
            transfer: selected,
            alwaysShowDetails: true,
          ),
        ),
      ],
    );
  }

  Widget _transferRow({
    required ActiveTransfer transfer,
    required bool selected,
    required ColorScheme colors,
  }) {
    final percent = (transfer.progress * 100).clamp(0, 100).round();
    return Material(
      color: selected ? colors.primaryContainer : colors.surface,
      borderRadius: BorderRadius.circular(AppTokens.r12),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.r12),
        onTap: () => setState(() => _selectedId = transfer.id),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transfer.fileName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppTokens.space4),
              Text(
                '${transfer.phase.label} · $percent%',
                maxLines: 1,
                style: TextStyle(
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontSize: 12,
                  fontFeatures: AppTokens.tabularNums,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
