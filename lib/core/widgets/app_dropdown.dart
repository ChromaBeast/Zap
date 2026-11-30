import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Themed dropdown field.
///
/// Props: `value`, `items`, `onChanged`, optional `label` and `hint`.
///
/// Example:
/// ```dart
/// AppDropdown<String>(
///   value: theme,
///   items: const [DropdownMenuItem(value: 'dark', child: Text('Dark'))],
///   onChanged: setTheme,
/// )
/// ```
class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? hint;

  const AppDropdown({
    super.key,
    required this.items,
    this.value,
    this.onChanged,
    this.label,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final field = DropdownButtonFormField<T>(
      initialValue: value,
      items: items,
      onChanged: onChanged,
      hint: hint == null ? null : Text(hint!),
      dropdownColor: AppTokens.cardFor(context),
      style: AppTokens.body.copyWith(color: AppTokens.textFor(context)),
      decoration: const InputDecoration(),
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label!,
          style: AppTokens.label.copyWith(color: AppTokens.textFor(context)),
        ),
        const SizedBox(height: AppTokens.space8),
        field,
      ],
    );
  }
}
