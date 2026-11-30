import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';

class ChecklistCompletedTile extends StatelessWidget {
  final SetupItem item;

  const ChecklistCompletedTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final subtitleText = item.completedSubtitle ?? item.subtitle;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: AppTokens.space12,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTokens.successFor(context)
                  .withValues(alpha: isDark ? 0.18 : 0.12),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.check_rounded,
              size: 18,
              color: AppTokens.successFor(context),
            ),
          ),
          const SizedBox(width: AppTokens.space12 + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
                if (subtitleText.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleText,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Text(
            AppCopy.text('ui8dd31791'),
            style: AppTokens.label.copyWith(
              color: AppTokens.successFor(context),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
