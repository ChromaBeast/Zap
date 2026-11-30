import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/l10n/app_copy.dart';

/// "Mark all as read" (tinted pill) and "Clear all" (text) above the list.
class NotificationActionsRow extends StatelessWidget {
  const NotificationActionsRow({
    super.key,
    required this.onMarkAllRead,
    required this.onClearAll,
  });

  final Future<void> Function() onMarkAllRead;
  final Future<void> Function() onClearAll;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.accentFor(context);
    final style = AppTokens.titleMd.copyWith(color: accent);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.r12),
    );
    return Row(
      children: [
        Expanded(
          child: Material(
            color: HomeToneColors.tint(context, HomeTone.blue),
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onMarkAllRead(),
              child: SizedBox(
                height: 40,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.check, size: 18, color: accent),
                    const SizedBox(width: AppTokens.space8),
                    Flexible(
                      child: Text(AppCopy.text('ui6d267c97'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Expanded(
          child: Material(
            color: Colors.transparent,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onClearAll(),
              child: SizedBox(
                height: 40,
                child: Center(
                  child: Text(AppCopy.text('ui797a9445'), style: style),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
