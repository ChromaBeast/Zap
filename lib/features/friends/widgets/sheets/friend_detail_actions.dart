import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// One detail action (favorite / remove / block).
class FriendDetailAction {
  const FriendDetailAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
}

/// Mobile sheet: grouped rows with trailing chevrons.
class FriendDetailActionList extends StatelessWidget {
  const FriendDetailActionList({super.key, required this.actions});

  final List<FriendDetailAction> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final action in actions)
            InkWell(
              onTap: action.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 52),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(action.icon, size: 20, color: _ink(context, action)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          action.label,
                          style: AppTokens.body.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: _ink(context, action),
                          ),
                        ),
                      ),
                      Icon(
                        AppDirectionalIcons.chevronRight,
                        size: 18,
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Desktop pane: outlined chip buttons, destructive one as plain text.
class FriendDetailActionChips extends StatelessWidget {
  const FriendDetailActionChips({super.key, required this.actions});

  final List<FriendDetailAction> actions;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final action in actions)
          TextButton.icon(
            onPressed: action.onTap,
            icon: Icon(action.icon, size: 16),
            label: Text(action.label),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              foregroundColor: _ink(context, action),
              backgroundColor: action.destructive
                  ? Colors.transparent
                  : AppTokens.cardFor(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.r12),
                side: action.destructive
                    ? BorderSide.none
                    : BorderSide(color: AppTokens.borderFor(context)),
              ),
              textStyle: AppTokens.label.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ),
      ],
    );
  }
}

Color _ink(BuildContext context, FriendDetailAction action) =>
    action.destructive
        ? AppTokens.dangerFor(context)
        : AppTokens.textFor(context);
