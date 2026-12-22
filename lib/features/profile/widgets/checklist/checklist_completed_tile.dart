import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// A finished step: a check and its title, nothing more.
class ChecklistCompletedTile extends StatelessWidget {
  final SetupItem item;

  const ChecklistCompletedTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space8,
      ),
      child: Row(
        children: [
          Icon(
            LucideIcons.circle_check,
            size: 20,
            color: AppTokens.successFor(context),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              item.title,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
