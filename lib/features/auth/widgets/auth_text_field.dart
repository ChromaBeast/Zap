import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_text_field.dart';

/// Auth form field: the design-system [AppTextField] with a required label.
class AuthTextField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final String? hint;
  final String? helperText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscure;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final GlobalKey<FormFieldState<String>>? fieldKey;

  const AuthTextField({
    super.key,
    required this.label,
    this.isRequired = false,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscure = false,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onFieldSubmitted,
    this.onChanged,
    this.fieldKey,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      isRequired: isRequired,
      hint: hint,
      helperText: helperText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      obscure: obscure,
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      onChanged: onChanged,
      fieldKey: fieldKey,
    );
  }
}
