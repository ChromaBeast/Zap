import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/file_selection/models/file_selection_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/internet_limit_banner.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';

/// Notices above the file list, each shown only when it applies: the
/// selection is over the friend internet limit, or some files lack a path.
class SelectionWarnings extends StatelessWidget {
  const SelectionWarnings({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final summary = summarizeSelectedFiles(controller.selectedFiles);
      final over = summary.exceedsFriendInternetLimit;
      if (!over && !summary.hasInvalidFiles) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space8,
          AppTokens.space16,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (over) InternetLimitBanner(summary: summary),
            if (over && summary.hasInvalidFiles)
              const SizedBox(height: AppTokens.space8),
            if (summary.hasInvalidFiles)
              _InvalidFilesNotice(
                invalidCount: summary.invalidCount,
                onRemove: () => controller.selectedFiles
                    .removeWhere(isInvalidSelectionFile),
              ),
          ],
        ),
      );
    });
  }
}

class _InvalidFilesNotice extends StatelessWidget {
  const _InvalidFilesNotice({
    required this.invalidCount,
    required this.onRemove,
  });

  final int invalidCount;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final danger = AppTokens.dangerFor(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.triangle_exclamation_point,
                    size: 18, color: danger),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: Text(
                    AppCopy.count(
                        invalidCount, 'uiMissingPathOne', 'uid7a29917'),
                    style: AppTokens.bodyMd.copyWith(
                      color: danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            AppButton(
              label: AppCopy.text('uif99fb30d'),
              icon: LucideIcons.trash,
              variant: AppButtonVariant.ghost,
              size: AppButtonSize.sm,
              onTap: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
