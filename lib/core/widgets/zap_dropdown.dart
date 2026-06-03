import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// Themed dropdown field.
///
/// Props: `value`, `items`, `onChanged`, optional `label` and `hint`.
///
/// Example:
/// ```dart
/// ZapDropdown<String>(
///   value: theme,
///   items: const [DropdownMenuItem(value: 'dark', child: Text('Dark'))],
///   onChanged: setTheme,
/// )
/// ```
class ZapDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? label;
  final String? hint;

  const ZapDropdown({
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
      dropdownColor: ZapTokens.cardFor(context),
      style: ZapTokens.body.copyWith(color: ZapTokens.textFor(context)),
      decoration: const InputDecoration(),
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label!,
          style: ZapTokens.label.copyWith(color: ZapTokens.textFor(context)),
        ),
        const SizedBox(height: ZapTokens.space8),
        field,
      ],
    );
  }
}
