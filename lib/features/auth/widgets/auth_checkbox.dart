import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_checkbox.dart';

/// Reusable modern checkbox row styled with Zap brand tokens and M3 Expressive physics.
class AuthCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? label;
  final String? labelText;

  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.labelText,
  }) : assert(label != null || labelText != null);

  @override
  Widget build(BuildContext context) {
    return AppCheckbox(
      value: value,
      onChanged: onChanged,
      label: label,
      labelText: labelText,
    );
  }
}
