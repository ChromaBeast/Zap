import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_copy.dart';

/// Flat 44px circular header action (bell, settings) with an optional unread
/// badge, matching the redesign's quiet icon buttons.
class HomeHeaderButton extends StatelessWidget {
  const HomeHeaderButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.unreadCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: AppTokens.cardFor(context),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, size: 20, color: AppTokens.textFor(context)),
        ),
      ),
    );
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        // The badge is decorative to screen readers, so the count is in the label.
        label: unreadCount > 0
            ? AppCopy.text('uiNavItemWithCount', [tooltip, '$unreadCount'])
            : tooltip,
        onTap: onTap,
        excludeSemantics: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            button,
            if (unreadCount > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  constraints:
                      const BoxConstraints(minWidth: 18, minHeight: 18),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTokens.dangerFor(context),
                    borderRadius: BorderRadius.circular(AppTokens.rFull),
                    border: Border.all(
                      color: AppTokens.backgroundFor(context),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: AppTokens.label.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
