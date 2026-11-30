import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppSectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool dim;
  final Color? color;
  final IconData? icon;

  const AppSectionHeader({
    super.key,
    required this.title,
    this.action,
    this.actionLabel,
    this.onAction,
    this.dim = false,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final resolvedAction = action ?? actionLabel;
    final resolvedColor = color ?? AppTokens.mutedTextFor(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: resolvedColor),
            const SizedBox(width: AppTokens.space4),
          ],
          Opacity(
            opacity: dim ? 0.75 : 1,
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontFamily: AppTokens.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: resolvedColor,
              ),
            ),
          ),
          if (resolvedAction != null) ...[
            const Spacer(),
            GestureDetector(
              onTap: onAction,
              child: Text(
                resolvedAction,
                style: TextStyle(
                  fontFamily: AppTokens.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
