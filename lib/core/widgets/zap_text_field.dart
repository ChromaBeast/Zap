import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapTextField extends StatefulWidget {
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

  const ZapTextField({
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
  State<ZapTextField> createState() => _ZapTextFieldState();
}


class _ZapTextFieldState extends State<ZapTextField> {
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
        ? ZapTokens.signalRose
        : _focused
            ? ZapTokens.signalBlue
            : Colors.transparent;
    final suffix = widget.obscure
        ? IconButton(
            tooltip: _obscureText ? 'Show password' : 'Hide password',
            icon: Icon(
              _obscureText ? LucideIcons.eye_off : LucideIcons.eye,
              size: 20,
              color: ZapTokens.mutedTextFor(context),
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
            style: ZapTokens.label.copyWith(
              color: ZapTokens.textFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space8),
        ],
        AnimatedContainer(
          duration: ZapMotion.quick,
          curve: ZapMotion.ease,
          decoration: BoxDecoration(
            color: ZapTokens.elevatedFor(context),
            borderRadius: BorderRadius.circular(ZapTokens.r16),
            boxShadow: signal == Colors.transparent
                ? null
                : ZapTokens.glow(signal, 16),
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
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.textFor(context),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
              ),
              errorText: widget.errorText,
              prefixIcon: widget.prefixIcon,
              suffixIcon: suffix,
              filled: true,
              fillColor: Colors.transparent,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: ZapTokens.space16,
                vertical: ZapTokens.space12,
              ),
              border: _border(Colors.transparent),
              enabledBorder: _border(Colors.transparent),
              focusedBorder: _border(ZapTokens.signalBlue),
              errorBorder: _border(ZapTokens.signalRose),
              focusedErrorBorder: _border(ZapTokens.signalRose),
            ),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(ZapTokens.r16),
      borderSide: BorderSide(color: color, width: 1.5),
    );
  }
}
