part of 'transfer_proof_sheet.dart';


class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key, this.height = 1, this.color});

  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount = (boxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color ?? Theme.of(context).dividerColor.withValues(alpha: 0.3),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class _ReceiptInfoRow extends StatelessWidget {
  const _ReceiptInfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SelectableText(
                value,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofActions extends StatelessWidget {
  const _ProofActions({
    required this.controller,
    required this.entries,
    required this.batchMode,
    required this.batchId,
    required this.metadata,
  });

  final HistoryFeatureState controller;
  final List<TransferHistoryTableData> entries;
  final bool batchMode;
  final String? batchId;
  final TransferHistoryMetadata? metadata;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            if (!batchMode)
              Expanded(
                child: OutlinedButton(
                  onPressed: () => controller.revealEntry(entries.first),
                  child: const Text('Reveal'),
                ),
              ),
            if (!batchMode) const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: () async {
                  if (batchMode) {
                    await controller.resendBatch(batchId);
                  } else {
                    await controller.resendEntry(entries.first);
                  }
                },
                child: Text(batchMode ? 'Resend batch' : 'Resend'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _shareProof,
            icon: const Icon(Icons.ios_share_rounded),
            label: const Text('Export / Share Proof'),
          ),
        ),
      ],
    );
  }

  Future<void> _shareProof() async {
    try {
      final payload = TransferProofExportV1(
        generatedAt: DateTime.now(),
        entries: entries,
        metadata: metadata,
      );
      final content = payload.toJsonString();
      await SharePlus.instance.share(
        ShareParams(
          text:
              'Zap Transfer Proof\\n${const JsonEncoder.withIndent('  ').convert(payload.toJson())}',
        ),
      );
      AppToast.success('Transfer proof exported');
      if (content.isEmpty) {
        AppToast.info('Proof payload was empty');
      }
    } catch (e) {
      AppToast.error('Could not export proof', detail: e.toString());
    }
  }
}
