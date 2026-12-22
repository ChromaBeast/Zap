import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/models/user_data_export_result.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(
            icon: LucideIcons.archive,
            title: AppCopy.text('ui819f3fe'),
            body: AppCopy.text('uib307f160'),
          ),
          if (lastExportLabel != null) ...[
            const SizedBox(height: AppTokens.space12),
            Text(
              AppCopy.text('uic748bef3', [(lastExportLabel).toString()]),
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context),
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
    return AppCard(
      child: Row(
        children: [
          AppStatusBadge(
              status: AppStatus.success, label: AppCopy.text('uie87485d0')),
          const Spacer(),
          AppButton(
            label: AppCopy.text('ui6964bb19'),
            icon: LucideIcons.download,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHeading(
            icon: LucideIcons.trash,
            destructive: true,
            title: AppCopy.text('ui76a85421'),
            body: AppCopy.text('uib10d4f4e'),
          ),
          const SizedBox(height: AppTokens.space16),
          AppButton(
            label: AppCopy.text('ui76a85421'),
            variant: AppButtonVariant.destructive,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Icon tile + 15/600 title + 13 muted body, used at the top of data cards.
class _CardHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final bool destructive;

  const _CardHeading({
    required this.icon,
    required this.title,
    required this.body,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSettingsIconTile(icon: icon, destructive: destructive),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
              const SizedBox(height: AppTokens.space2),
              Text(
                body,
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.mutedTextFor(context),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
