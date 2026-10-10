import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

/// Clean, modern input field styled with Zap brand design tokens.
class AuthTextField extends StatefulWidget {
  final String label;
  final bool isRequired;
  final String? hint;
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
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  FocusNode? _internalNode;
  late bool _obscureText;
  bool _focused = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscure;
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalNode)?.removeListener(_onFocusChange);
    _internalNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final activeColor = AppTokens.signalBlue;
    final restingBorder = isDark
        ? AppTokens.borderFor(context).withValues(alpha: 0.75)
        : AppTokens.borderFor(context).withValues(alpha: 0.55);
    final fillBg = AppTokens.elevatedFor(context);
    final mutedText = AppTokens.mutedTextFor(context);

    final suffix = widget.obscure
        ? AppIconButton(
            semanticLabel: _obscureText
                ? AppCopy.text('ui500e3555')
                : AppCopy.text('uicd577cde'),
            icon: _obscureText ? LucideIcons.eye_off : LucideIcons.eye,
            iconSize: 19,
            size: 32,
            color: mutedText,
            onTap: () => setState(() => _obscureText = !_obscureText),
          )
        : widget.suffixIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: AppTokens.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTokens.textFor(context),
              ),
            ),
            if (widget.isRequired)
              Text(
                ' *',
                style: AppTokens.bodyMd.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTokens.signalRose,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.space8),
        AnimatedContainer(
          duration: AppMotion.quick,
          curve: AppMotion.ease,
          decoration: BoxDecoration(
            color: fillBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextFormField(
            key: widget.fieldKey,
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: _obscureText,
            textAlignVertical: TextAlignVertical.center,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onFieldSubmitted,
            validator: widget.validator,
            style: AppTokens.body.copyWith(
              color: AppTokens.textFor(context),
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTokens.body.copyWith(
                color: mutedText.withValues(alpha: 0.85),
                fontSize: 14,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: 14, right: 10),
                      child: Align(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: widget.prefixIcon,
                      ),
                    )
                  : null,
              prefixIconConstraints: const BoxConstraints(
                minWidth: 44,
                minHeight: 44,
              ),
              suffixIcon: suffix == null
                  ? null
                  : Align(widthFactor: 1, heightFactor: 1, child: suffix),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: 15,
              ),
              border: _border(restingBorder, width: 1.2),
              enabledBorder: _border(restingBorder, width: 1.2),
              focusedBorder: _border(activeColor, width: 1.8),
              errorBorder: _border(AppTokens.signalRose, width: 1.2),
              focusedErrorBorder: _border(AppTokens.signalRose, width: 1.8),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.2}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
