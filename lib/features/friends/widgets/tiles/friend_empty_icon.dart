import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// 72px friend-tinted circle with a purple glyph (Figma empty states).
class FriendEmptyIcon extends StatelessWidget {
  const FriendEmptyIcon({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final dark = AppTokens.isDark(context);
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dark
            ? AppTokens.signalPurple.withValues(alpha: 0.18)
            : const Color(0xFFF5E8FD),
      ),
      child: Icon(
        icon,
        size: 30,
        color: dark ? AppTokens.signalPurple : AppTokens.friendStrong,
      ),
    );
  }
}
