import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final bool autoFocus;
  final TextInputAction textInputAction;

  const AppSearchBar({
    super.key,
    this.controller,
    this.hint = 'Search…',
    this.onChanged,
    this.onClear,
    this.autoFocus = false,
    this.textInputAction = TextInputAction.search,
  });

  @override
  State<AppSearchBar> createState() => _ZapSearchBarState();
}

class _ZapSearchBarState extends State<AppSearchBar> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _showClearButton = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode = FocusNode()..addListener(_onFocusChanged);
    _controller.addListener(_onTextChanged);
    _showClearButton = _controller.text.isNotEmpty;
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.removeListener(_onTextChanged);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (_focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  void _onTextChanged() {
    final show = _controller.text.isNotEmpty;
    if (show != _showClearButton) {
      setState(() => _showClearButton = show);
    }
  }

  void _handleClear() {
    _controller.clear();
    widget.onChanged?.call('');
    widget.onClear?.call();
  }

  @override
  Widget build(BuildContext context) {
    // Figma "Text Field": sunken 52px field, radius 16, hairline at rest and a
    // 2px accent ring on focus. No glow.
    final ring = _focused
        ? AppTokens.accentFor(context)
        : AppTokens.subtleBorderFor(context);

    return Semantics(
      textField: true,
      label: widget.hint,
      child: AnimatedContainer(
        duration: AppMotion.quick,
        curve: AppMotion.ease,
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          color: AppTokens.elevatedFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r16),
          border: Border.all(color: ring, width: _focused ? 2 : 1),
        ),
        child: TextField(
          textAlignVertical: TextAlignVertical.center,
          controller: _controller,
          focusNode: _focusNode,
          autofocus: widget.autoFocus,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          style: AppTokens.body.copyWith(
            fontSize: 15,
            color: AppTokens.textFor(context),
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTokens.body.copyWith(
              fontSize: 15,
              color: AppTokens.mutedTextFor(context),
            ),
            prefixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 10),
              child: Icon(
                LucideIcons.search,
                size: 20,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 46, minHeight: 20),
            suffixIcon: _showClearButton
                ? IconButton(
                    tooltip: AppCopy.text('ui5a13e946'),
                    icon: const Icon(LucideIcons.x, size: 18),
                    onPressed: _handleClear,
                    color: AppTokens.mutedTextFor(context),
                  )
                : null,
            filled: true,
            fillColor: Colors.transparent,
            isDense: true,
            contentPadding: const EdgeInsetsDirectional.fromSTEB(0, 14, 16, 14),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
