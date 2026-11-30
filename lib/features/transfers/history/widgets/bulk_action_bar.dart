import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

class BulkActionBar extends StatelessWidget {
  final int count;
  final bool visible;
  final VoidCallback? onShare;
  final VoidCallback onResend;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  const BulkActionBar({
    super.key,
    required this.count,
    required this.visible,
    this.onShare,
    required this.onResend,
    required this.onRemove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.5),
      duration: AppMotion.normal,
      curve: AppMotion.spring,
      child: Container(
        decoration: BoxDecoration(
          color: AppTokens.elevatedSurfaceFor(context),
          border: Border(
            top: BorderSide(color: AppTokens.subtleBorderFor(context)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space8, vertical: AppTokens.space8),
            child: Row(
              children: [
                if (onShare != null)
                  _BulkAction(
                    icon: LucideIcons.share_2,
                    label: AppCopy.translate('Share'),
                    color: AppTokens.textFor(context),
                    onTap: onShare!,
                  ),
                _BulkAction(
                  icon: LucideIcons.rotate_cw,
                  label: AppCopy.text('ui121c8c1e'),
                  color: AppTokens.textFor(context),
                  onTap: onResend,
                ),
                _BulkAction(
                  icon: LucideIcons.archive,
                  label: AppCopy.text('ui21a5901d'),
                  color: AppTokens.textFor(context),
                  onTap: onRemove,
                ),
                _BulkAction(
                  icon: LucideIcons.trash,
                  label: AppCopy.text('ui5797ea6a'),
                  color: AppTokens.dangerFor(context),
                  onTap: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Icon 22 over a 12/500 caption label.
class _BulkAction extends StatelessWidget {
  const _BulkAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.r12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: AppTokens.space4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.label.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
