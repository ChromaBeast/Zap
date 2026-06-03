import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

String? exportTimeLabel(Map<String, dynamic> export) {
  final raw = export['createdAt'] ?? export['generatedAt'] ?? export['timestamp'];
  if (raw == null) return 'recently';
  final parsed = DateTime.tryParse(raw.toString());
  if (parsed == null) return raw.toString();
  return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
}

class ExportCard extends StatelessWidget {
  final bool isBusy;
  final String? lastExportLabel;
  final VoidCallback? onRequest;

  const ExportCard({
    super.key,
    required this.isBusy,
    required this.lastExportLabel,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Your Data',
            style: ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            'Generate a package containing your account settings and transfer metadata statistics.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          if (lastExportLabel != null) ...[
            const SizedBox(height: ZapTokens.space12),
            Text(
              'Last requested $lastExportLabel',
              style: ZapTokens.label.copyWith(
                color: ZapTokens.tertiaryTextFor(context),
              ),
            ),
          ],
          const SizedBox(height: ZapTokens.space16),
          ZapButton(
            label: 'Request Export',
            variant: ZapButtonVariant.secondary,
            isLoading: isBusy,
            onTap: onRequest,
          ),
        ],
      ),
    );
  }
}

class DownloadCard extends StatelessWidget {
  final VoidCallback onDownload;

  const DownloadCard({super.key, required this.onDownload});

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      glow: ZapTokens.signalGreen,
      child: Row(
        children: [
          const ZapStatusBadge(status: ZapStatus.success, label: 'Export Ready'),
          const Spacer(),
          ZapButton(
            label: 'Download',
            icon: Icons.download_rounded,
            onTap: onDownload,
          ),
        ],
      ),
    );
  }
}

class DeleteCard extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteCard({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      glow: ZapTokens.signalRose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Delete Account',
            style: ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            'Once you delete your account, there is no going back.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          ZapButton(
            label: 'Delete Account',
            variant: ZapButtonVariant.destructive,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
