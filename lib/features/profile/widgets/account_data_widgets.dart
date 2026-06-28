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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Your Data',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            'Generate a package containing your account settings and transfer metadata statistics.',
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
            ),
          ),
          if (lastExportLabel != null) ...[
            const SizedBox(height: AppTokens.space12),
            Text(
              'Last requested $lastExportLabel',
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context).withValues(alpha: 0.6),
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(
          color: AppTokens.signalGreen.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: AppGlassCard(
        blur: 20,
        opacity: isDark ? 0.45 : 0.65,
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
      ),
    );
  }
}

class DeleteCard extends StatelessWidget {
  final VoidCallback onDelete;

  const DeleteCard({super.key, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(
          color: AppTokens.signalRose.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: AppGlassCard(
        blur: 20,
        opacity: isDark ? 0.45 : 0.65,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Delete Account',
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Once you delete your account, there is no going back.',
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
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
      ),
    );
  }
}
