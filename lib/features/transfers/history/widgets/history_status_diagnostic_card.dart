import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class HistoryStatusDiagnosticCard extends StatelessWidget {
  const HistoryStatusDiagnosticCard({
    super.key,
    required this.item,
    this.metadata,
  });

  final TransferHistoryTableData item;
  final TransferHistoryMetadata? metadata;

  @override
  Widget build(BuildContext context) {
    final outcome = historyOutcomeForEntry(item, metadata: metadata);
    final isSuccess = outcome?.isSuccess ?? false;
    final isCancelled = outcome == TransferOutcome.cancelled;
    final isNeutral = isCancelled || outcome == TransferOutcome.skipped;

    final tone = outcome == TransferOutcome.completed
        ? HistoryTone.success
        : (isNeutral ? HistoryTone.neutral : HistoryTone.danger);
    final fg = tone.fg(context);

    final statusText = historyStatusPresentationForOutcome(outcome).label;

    final detail = metadata?.detail ??
        (isCancelled
            ? AppCopy.text('uiTransferWasCancelled')
            : (isSuccess ? null : AppCopy.text('uiTransferFailedToComplete')));

    final route = metadata?.routeLabel ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: tone.tint(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DiagnosticIcon(
            outcome: outcome,
            fg: fg,
            isCancelled: isCancelled,
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DiagnosticHeader(
                  route: route,
                  statusText: statusText,
                  fg: fg,
                ),
                if (detail != null && detail.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    detail,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.textFor(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosticIcon extends StatelessWidget {
  const _DiagnosticIcon({
    required this.outcome,
    required this.fg,
    required this.isCancelled,
  });

  final TransferOutcome? outcome;
  final Color fg;
  final bool isCancelled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Icon(
        outcome == TransferOutcome.completed
            ? LucideIcons.circle_check
            : (outcome == TransferOutcome.skipped
                ? LucideIcons.skip_forward
                : (isCancelled
                    ? LucideIcons.circle_x
                    : LucideIcons.circle_exclamation_point)),
        color: fg,
        size: 22,
      ),
    );
  }
}

class _DiagnosticHeader extends StatelessWidget {
  const _DiagnosticHeader({
    required this.route,
    required this.statusText,
    required this.fg,
  });

  final String route;
  final String statusText;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            statusText,
            style: AppTokens.titleMd.copyWith(color: fg),
          ),
        ),
        if (route.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTokens.elevatedSurfaceFor(context),
              borderRadius: BorderRadius.circular(AppTokens.rFull),
            ),
            child: Text(
              route,
              style: AppTokens.label.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ),
      ],
    );
  }
}
