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
  });

  @override
  State<AppTextField> createState() => _ZapTextFieldState();
}


class _ZapTextFieldState extends State<AppTextField> {
  final _focusNode = FocusNode();
  late bool _obscureText;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscure;
    _focusNode.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signal = widget.errorText != null
        ? AppTokens.signalRose
        : _focused
            ? AppTokens.signalBlue
            : Colors.transparent;
    final suffix = widget.obscure
        ? IconButton(
            tooltip: _obscureText ? 'Show password' : 'Hide password',
            icon: Icon(
              _obscureText ? LucideIcons.eye_off : LucideIcons.eye,
              size: 20,
              color: AppTokens.mutedTextFor(context),
            ),
            onPressed: () => setState(() => _obscureText = !_obscureText),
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
          duration: AppMotion.quick,
          curve: AppMotion.ease,
          decoration: BoxDecoration(
            color: AppTokens.elevatedFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r16),
            boxShadow: signal == Colors.transparent
                ? null
                : AppTokens.glow(signal, 16),
          ),
          child: TextFormField(
            focusNode: _focusNode,
            controller: widget.controller,
            obscureText: _obscureText,
            keyboardType: widget.keyboardType,
            onChanged: widget.onChanged,
            validator: widget.validator,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.textFor(context),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
              errorText: widget.errorText,
              prefixIcon: widget.prefixIcon,
              suffixIcon: suffix,
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space12,
              ),
              border: _border(Colors.transparent),
              enabledBorder: _border(Colors.transparent),
              focusedBorder: _border(AppTokens.signalBlue),
              errorBorder: _border(AppTokens.signalRose),
              focusedErrorBorder: _border(AppTokens.signalRose),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.r16),
      borderSide: BorderSide(color: color, width: 1.5),
    );
  }
}
