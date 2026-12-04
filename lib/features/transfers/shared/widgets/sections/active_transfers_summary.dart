import 'package:zap/shared/utils/locale_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_progress_bar.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_aggregate.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';

/// One line for a batch: how many are running, overall size-weighted
/// progress, and Cancel all. Shown above the per-file cards once two or more
/// transfers run at the same time.
class ActiveTransfersSummary extends StatelessWidget {
  const ActiveTransfersSummary({super.key, required this.transfers});

  final List<ActiveTransfer> transfers;

  /// The cancel action of a running row, whichever slot it is in.
  static VoidCallback? cancelActionOf(ActiveTransfer row) {
    if (row.phase.isTerminal) return null;
    if (row.actionKind == TransferActionKind.cancel) return row.action;
    if (row.secondaryActionKind == TransferActionKind.cancel) {
      return row.secondaryAction;
    }
    return null;
  }

  Future<void> _confirmCancelAll(List<VoidCallback> actions) async {
    final confirmed = await Zap.dialog<bool>(AppConfirmDialog(
      titleText: AppCopy.text('uiCancelAllTitle'),
      contentText: AppCopy.text('uiCancelAllBody', ['${actions.length}']),
      primaryLabel: AppCopy.text('uiCancelAll'),
      primaryDestructive: true,
      onPrimary: () => Zap.back<bool>(result: true),
      secondaryLabel: AppCopy.text('ui76e862a'), // Keep going
      onSecondary: () => Zap.back<bool>(result: false),
    ));
    if (confirmed == true) BulkTransferCancel.run(actions);
  }

  @override
  Widget build(BuildContext context) {
    final running =
        transfers.where((row) => !row.phase.isTerminal).toList(growable: false);
    if (running.length < 2) return const SizedBox.shrink();
    final aggregate = TransferAggregate.of(running);
    final cancels = running
        .map(cancelActionOf)
        .whereType<VoidCallback>()
        .toList(growable: false);
    final moved = aggregate.transferredBytes;
    final total = aggregate.totalBytes;
    final percent = (aggregate.progress * 100).clamp(0, 100).round();
    final detail = moved != null && total != null
        ? AppCopy.text(
            'uiTransferBytesOf', [_formatBytes(moved), _formatBytes(total)])
        : LocaleFormat.percent(percent);
    final muted = AppTokens.mutedTextFor(context);
    return Container(
      margin: const EdgeInsets.only(top: AppTokens.space4),
      padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12,
          AppTokens.space8, AppTokens.space12),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(LucideIcons.layers, size: 18, color: muted),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppCopy.text('uif61870e7', ['${running.length}']),
                    style: AppTokens.titleMd
                        .copyWith(color: AppTokens.textFor(context)),
                  ),
                  Text(
                    detail,
                    style: AppTokens.bodyMd.copyWith(
                        color: muted, fontFeatures: AppTokens.tabularNums),
                  ),
                ],
              ),
            ),
            if (cancels.length >= 2)
              TextButton(
                onPressed: () => _confirmCancelAll(cancels),
                style: TextButton.styleFrom(
                    foregroundColor: AppTokens.dangerFor(context)),
                child: Text(AppCopy.text('uiCancelAll')),
              ),
          ]),
          const SizedBox(height: AppTokens.space8),
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.space8),
            child: Semantics(
              label: AppCopy.text('uif61870e7', ['${running.length}']),
              value: LocaleFormat.percent(percent),
              child: AppProgressBar(value: aggregate.progress, height: 6),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatBytes(int bytes) {
  const gb = 1024 * 1024 * 1024, mb = 1024 * 1024;
  if (bytes >= gb) return '${LocaleFormat.fixed(bytes / gb, 1)} GB';
  if (bytes >= mb) return '${LocaleFormat.fixed(bytes / mb, 1)} MB';
  if (bytes >= 1024) return '${LocaleFormat.fixed(bytes / 1024, 0)} KB';
  return '$bytes B';
}
