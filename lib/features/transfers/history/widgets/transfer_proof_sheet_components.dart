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
              'AppResources Transfer Proof\\n${const JsonEncoder.withIndent('  ').convert(payload.toJson())}',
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
