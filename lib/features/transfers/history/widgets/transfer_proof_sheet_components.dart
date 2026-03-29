part of 'transfer_proof_sheet.dart';

class _ProofBadge extends StatelessWidget {
  const _ProofBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ProofRow extends StatelessWidget {
  const _ProofRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.62),
                ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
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
  });

  final HistoryController controller;
  final List<TransferHistoryTableData> entries;
  final bool batchMode;
  final String? batchId;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
