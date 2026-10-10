import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final bool obscure;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  /// Supply a node to chain fields together with [textInputAction] and
  /// [onFieldSubmitted]. When null the field manages its own node.
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;

  /// Required for password managers and platform autofill to see the field.
  /// An enclosing [AutofillGroup] does nothing without these.
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;
  final AutovalidateMode? autovalidateMode;

  /// Handle on the inner form field. Use it when one field's validity depends on
  /// another's value — signup's confirm-password pair — and has to be re-checked
  /// without validating (and so error-flagging) the whole form.
  final GlobalKey<FormFieldState<String>>? fieldKey;

  const AppTextField({
    super.key,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.obscure = false,
    this.readOnly = false,
    this.onTap,
    this.controller,
    this.keyboardType,
    this.onChanged,
    this.validator,
    this.focusNode,
    this.textInputAction,
    this.autofillHints,
    this.onFieldSubmitted,
    this.enabled = true,
    this.autovalidateMode,
    this.fieldKey,
  });

  @override
  State<AppTextField> createState() => _ZapTextFieldState();
}

class _ZapTextFieldState extends State<AppTextField> {
  FocusNode? _internalNode;
  late bool _obscureText;
  bool _focused = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscure;
    _focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalNode)?.removeListener(_onFocus);
      _focusNode.addListener(_onFocus);
      _onFocus();
    }
  }

  @override
  void dispose() {
    (widget.focusNode ?? _internalNode)?.removeListener(_onFocus);
    _internalNode?.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    // Null means "resting": no glow. The boundary is carried by a hairline
    // instead, and it has to be a mid-tone to be seen at all: the field fill
    // (#ECE9E3) sits 1.05:1 from the card behind it, and the app's `borderFor`
    // divider colour is only 1.24:1 against that fill. Muted ink at 0.8 lands
    // around 3.1:1 in light and 4.1:1 in dark, clearing the 3:1 that WCAG asks
    // for a control's boundary.
    final accent = hasError
        ? AppTokens.signalRose
        : _focused
            ? AppTokens.signalBlue
            : null;
    final restingBorder =
        AppTokens.mutedTextFor(context).withValues(alpha: 0.8);
    final suffix = widget.obscure
        ? IconButton(
            tooltip: _obscureText
                ? AppCopy.text('ui500e3555')
                : AppCopy.text('uicd577cde'),
            icon: Icon(
              _obscureText ? LucideIcons.eye_off : LucideIcons.eye,
              size: 20,
              color: AppTokens.mutedTextFor(context),
            ),
            onPressed: widget.enabled
                ? () => setState(() => _obscureText = !_obscureText)
                : null,
          )
        : widget.suffixIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTokens.label.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space8),
        ],
        AnimatedContainer(
          duration: AppMotion.fadeFor(context, AppMotion.quick),
          curve: AppMotion.emphasizedOut,
          decoration: BoxDecoration(
            color: widget.enabled
                ? AppTokens.elevatedFor(context)
                : AppTokens.elevatedFor(context).withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(AppTokens.r16),
            boxShadow: accent == null ? null : AppTokens.glow(accent, 16),
          ),
          child: TextFormField(
            key: widget.fieldKey,
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: _obscureText,
            textAlignVertical: TextAlignVertical.center,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.enabled ? widget.autofillHints : null,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onFieldSubmitted,
            validator: widget.validator,
            autovalidateMode: widget.autovalidateMode,
            readOnly: widget.readOnly,
            enabled: widget.enabled,
            onTap: widget.onTap,
            style: AppTokens.body.copyWith(
              color: AppTokens.textFor(context),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTokens.body.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
              errorText: widget.errorText,
              errorStyle: AppTokens.label.copyWith(
                color: AppTokens.signalRose,
              ),
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Align(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: widget.prefixIcon,
                    ),
              suffixIcon: suffix == null
                  ? null
                  : Align(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: suffix,
                    ),
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space12,
              ),
              border: _border(restingBorder, width: 1),
              enabledBorder: _border(restingBorder, width: 1),
              disabledBorder: _border(
                restingBorder.withValues(alpha: 0.5),
                width: 1,
              ),
              focusedBorder: _border(AppTokens.signalBlue),
              errorBorder: _border(AppTokens.signalRose, width: 1),
              focusedErrorBorder: _border(AppTokens.signalRose),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color, {double width = 1.5}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.r16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}
