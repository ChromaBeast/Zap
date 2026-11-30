import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppColorSwatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  final String? label;

  const AppColorSwatch({
    super.key,
    required this.color,
    this.selected = false,
    this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label ?? AppCopy.text('ui9c70263c'),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: selected ? 1.1 : 1,
            duration: AppMotion.quick,
            curve: AppMotion.spring,
            child: AnimatedContainer(
              duration: AppMotion.quick,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? Colors.white : Colors.transparent,
                  width: 2,
                ),
                boxShadow: selected ? AppTokens.glow(color, 18) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
