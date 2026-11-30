import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppBadge extends StatelessWidget {
  final Widget child;
  final int count;
  final bool showZero;
  final Color color;

  const AppBadge({
    super.key,
    required this.child,
    required this.count,
    this.showZero = false,
    this.color = AppTokens.signalRose,
  });

  @override
  Widget build(BuildContext context) {
    if (count == 0 && !showZero) {
      return child;
    }

    return M3EBadge(
      count: count,
      maxCount: 99,
      backgroundColor: color,
      foregroundColor: Colors.white,
      child: child,
    );
  }
}
