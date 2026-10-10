import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/models/user_data_export_result.dart';

String? exportTimeLabel(UserDataExportResult export) {
  return export.formattedTimeLabel;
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
            AppCopy.text('ui819f3fe'),
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            AppCopy.text('uib307f160'),
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
            ),
          ),
          if (lastExportLabel != null) ...[
            const SizedBox(height: AppTokens.space12),
            Text(
              AppCopy.text('uic748bef3', [(lastExportLabel).toString()]),
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context).withValues(alpha: 0.6),
              ),
            ),
          ],
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: AppCopy.text('ui4cbbbdfc'),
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
            AppStatusBadge(
                status: AppStatus.success, label: AppCopy.text('uie87485d0')),
            const Spacer(),
            AppButton(
              label: AppCopy.text('ui6964bb19'),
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
              AppCopy.text('ui76a85421'),
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              AppCopy.text('uib10d4f4e'),
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context).withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: AppCopy.text('ui76a85421'),
              variant: AppButtonVariant.destructive,
              onTap: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
