import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Your Data',
            style: AppTokens.titleMd.copyWith(color: AppTokens.textFor(context)),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            'Generate a package containing your account settings and transfer metadata statistics.',
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          if (lastExportLabel != null) ...[
            const SizedBox(height: AppTokens.space12),
            Text(
              'Last requested $lastExportLabel',
              style: AppTokens.label.copyWith(
                color: AppTokens.tertiaryTextFor(context),
              ),
            ),
          ],
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: 'Request Export',
            variant: AppButtonVariant.secondary,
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
    return AppCard(
      glow: AppTokens.signalGreen,
      child: Row(
        children: [
          const AppStatusBadge(status: AppStatus.success, label: 'Export Ready'),
          const Spacer(),
          AppButton(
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
    return AppCard(
      glow: AppTokens.signalRose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Delete Account',
            style: AppTokens.titleMd.copyWith(color: AppTokens.textFor(context)),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            'Once you delete your account, there is no going back.',
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: 'Delete Account',
            variant: AppButtonVariant.destructive,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
