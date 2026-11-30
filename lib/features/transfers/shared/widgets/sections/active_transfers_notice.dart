import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/l10n/app_copy.dart';

/// Tells iOS users, above the running transfers, that leaving the app pauses
/// them. Other platforms keep transferring in the background.
class ActiveTransfersNotice extends StatelessWidget {
  const ActiveTransfersNotice({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.accentFor(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppTokens.space16),
      padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16, vertical: AppTokens.space12),
      decoration: BoxDecoration(
        color: HomeToneColors.tint(context, HomeTone.blue),
        borderRadius: BorderRadius.circular(AppTokens.r16),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.arrow_left_right, size: 20, color: accent),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppCopy.text('uif61870e7', ['$count']),
                  style: AppTokens.titleMd
                      .copyWith(color: AppTokens.textFor(context)),
                ),
                Text(
                  AppCopy.text('ui502b7d7a'),
                  style: AppTokens.bodyMd
                      .copyWith(color: AppTokens.mutedTextFor(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
