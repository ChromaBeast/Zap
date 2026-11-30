import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  const AppChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return M3EChip(
      label: label,
      type: isSelected ? M3EChipType.filter : M3EChipType.assist,
      selected: isSelected,
      elevated: isSelected,
      leading: icon != null
          ? Icon(
              icon,
              size: 16,
              color: isSelected
                  ? AppTokens.textFor(context)
                  : AppTokens.mutedTextFor(context),
            )
          : null,
      onPressed: onTap,
    );
  }
}
