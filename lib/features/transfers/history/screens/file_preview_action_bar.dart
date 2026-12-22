import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FilePreviewActionBar extends StatelessWidget {
  final TransferHistoryTableData item;

  const FilePreviewActionBar({
    super.key,
    required this.item,
  });

  Future<void> _handleOpen() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error(AppCopy.text('ui500bcacd'));
      return;
    }
    try {
      final opened = await HistoryFileActionsService().openPath(path);
      if (!opened) {
        AppToast.error(AppCopy.text('ui1acb7a85'));
      }
    } catch (e) {
      AppToast.error(AppCopy.text('ui8d6d2c2f'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    }
  }

  Future<void> _handleShare() async {
    final path = item.filePath;
    if (path == null || path.isEmpty) {
      AppToast.error(AppCopy.text('ui500bcacd'));
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(files: <XFile>[XFile(path)]),
      );
    } catch (e) {
      AppToast.error(AppCopy.text('ui59caa9be'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    // The preview is always on black media chrome, so the bar uses the dark
    // raised surface in both themes.
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      decoration: BoxDecoration(
        color:
            AppColorSchemes.dark.surfaceContainerHigh.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppTokens.r24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _PreviewAction(
              icon: LucideIcons.share_2,
              label: AppCopy.text('ui4f856dd8'),
              onTap: _handleShare,
            ),
            _PreviewAction(
              icon: LucideIcons.arrow_up_right,
              label: AppCopy.text('ui3e890e04'),
              onTap: _handleOpen,
            ),
            _PreviewAction(
              icon: LucideIcons.info,
              label: AppCopy.text('uiec24245'),
              onTap: () => Zap.toNamed(AppRoutes.fileDetails, arguments: item),
            ),
          ],
        ),
      ),
    );
  }
}

/// White icon 22 over a 12/500 caption.
class _PreviewAction extends StatelessWidget {
  const _PreviewAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.r16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: AppColorSchemes.dark.onSurface),
                const SizedBox(height: AppTokens.space4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTokens.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColorSchemes.dark.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
