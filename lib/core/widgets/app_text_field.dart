import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_shake.dart';

/// Design-system text field: visible label above, a 52px sunken field with a
/// 16 radius, a 2px ring when focused or in error, and helper/error text below.
class AppTextField extends StatefulWidget {
  final String? label;

  /// Adds a danger-coloured asterisk after [label].
  final bool isRequired;
  final String? hint;

  /// Quiet guidance under the field; replaced by the error while one shows.
  final String? helperText;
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
    this.isRequired = false,
    this.hint,
    this.helperText,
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

  /// Field height from the design system.
  static const double height = 52;

  @override
  State<AppTextField> createState() => _ZapTextFieldState();
}

class _ZapTextFieldState extends State<AppTextField> {
  FocusNode? _internalNode;
  late bool _obscureText;

  bool get _wrapsLongText =>
      !widget.obscure && widget.keyboardType == TextInputType.emailAddress;
  bool _validatorError = false;

  /// Failed submits and newly shown errors, counted to re-trigger the shake.
  int _failures = 0;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscure;
  }

  @override
  void dispose() {
    _internalNode?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.errorText == null && widget.errorText != null) _failures++;
  }

  /// Runs the caller's validator and remembers whether it failed, so the
  /// trailing alert icon can follow form validation as well as [errorText].
  String? _validate(String? value) {
    final error = widget.validator?.call(value);
    final failed = error != null;
    // A plain field shakes on every failed submit. A field that may be
    // validated live (an autovalidate mode, or a caller re-checking it through
    // [fieldKey] as the user types elsewhere) can't tell a submit from a
    // re-check, so it only shakes when its error first appears.
    bool manual(AutovalidateMode? mode) =>
        mode == null || mode == AutovalidateMode.disabled;
    final onSubmitOnly = widget.fieldKey == null &&
        manual(widget.autovalidateMode) &&
        manual(Form.maybeOf(context)?.widget.autovalidateMode);
    final shake = failed && (onSubmitOnly || !_validatorError);
    if (shake) _failures++;
    if (failed != _validatorError || shake) {
      _validatorError = failed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
    return error;
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null || _validatorError;
    final muted = AppTokens.mutedTextFor(context);

    return AppShake(
      // A new count for each failure; zero (no failure yet) never shakes.
      trigger: _failures == 0 ? null : _failures,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null) ...[
            // The field itself carries the label for screen readers below.
            _FieldLabel(
              muted: muted,
              danger: AppTokens.dangerFor(context),
              label: widget.label,
              isRequired: widget.isRequired,
            ),
            const SizedBox(height: AppTokens.space8),
          ],
          Semantics(
            label: widget.label,
            child: TextFormField(
              key: widget.fieldKey,
              // Keep the error/status line under the field visible above the
              // keyboard when the field scrolls into view.
              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              focusNode: _focusNode,
              controller: widget.controller,
              obscureText: _obscureText,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: widget.keyboardType,
              // Long email addresses wrap instead of scrolling out of view, so
              // people can check what they typed (QA-026).
              minLines: 1,
              maxLines: _wrapsLongText ? 3 : 1,
              textInputAction: widget.textInputAction,
              autofillHints: widget.enabled ? widget.autofillHints : null,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onFieldSubmitted,
              validator: widget.validator == null ? null : _validate,
              autovalidateMode: widget.autovalidateMode,
              readOnly: widget.readOnly,
              enabled: widget.enabled,
              onTap: widget.onTap,
              cursorColor: AppTokens.accentFor(context),
              style:
                  AppTokens.body.copyWith(color: AppTokens.textFor(context)),
              decoration: _decoration(
                context,
                hasError: hasError,
                trailing: _trailing(context, hasError: hasError),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Show/hide toggle (or the caller's suffix) and the error alert icon.
  List<Widget> _trailing(BuildContext context, {required bool hasError}) {
    final muted = AppTokens.mutedTextFor(context);
    return <Widget>[
      if (widget.obscure)
        IconButton(
          tooltip: _obscureText
              ? AppCopy.text('ui500e3555')
              : AppCopy.text('uicd577cde'),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(
            _obscureText ? LucideIcons.eye_off : LucideIcons.eye,
            size: 20,
            color: muted,
          ),
          onPressed: widget.enabled
              ? () => setState(() => _obscureText = !_obscureText)
              : null,
        )
      else if (widget.suffixIcon != null)
        widget.suffixIcon!,
      if (hasError)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppTokens.space4),
          child: Icon(LucideIcons.circle_exclamation_point,
              size: 20, color: AppTokens.dangerFor(context)),
        ),
    ];
  }

  InputDecoration _decoration(BuildContext context,
      {required bool hasError, required List<Widget> trailing}) {
    final danger = AppTokens.dangerFor(context);
    final muted = AppTokens.mutedTextFor(context);
    final fill = AppTokens.elevatedFor(context);
    final restingBorder = AppTokens.borderFor(context);
    return InputDecoration(
      hintText: widget.hint,
      hintStyle: AppTokens.body.copyWith(color: muted),
      errorText: widget.errorText,
      errorMaxLines: 3,
      errorStyle: AppTokens.bodyMd.copyWith(color: danger),
      helperText: widget.helperText,
      helperMaxLines: 3,
      helperStyle: AppTokens.bodyMd.copyWith(
        color: AppTokens.mutedTextFor(context),
      ),
      prefixIcon: widget.prefixIcon == null
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppTokens.space16,
                end: AppTokens.space12,
              ),
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: IconTheme.merge(
                  data: IconThemeData(color: muted, size: 20),
                  child: widget.prefixIcon!,
                ),
              ),
            ),
      prefixIconConstraints: const BoxConstraints(minHeight: 48),
      suffixIcon: trailing.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsetsDirectional.only(end: AppTokens.space12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: trailing,
              ),
            ),
      suffixIconConstraints: const BoxConstraints(minHeight: 48),
      filled: true,
      fillColor: widget.enabled ? fill : fill.withValues(alpha: 0.55),
      isDense: true,
      // 14 + a 24px line (15 * 1.6) + 14 = the 52px field height.
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: 14,
      ),
      border: _border(restingBorder, 1),
      enabledBorder:
          _border(hasError ? danger : restingBorder, hasError ? 2 : 1),
      disabledBorder: _border(restingBorder.withValues(alpha: 0.5), 1),
      focusedBorder:
          _border(hasError ? danger : AppTokens.accentFor(context), 2),
      errorBorder: _border(danger, 2),
      focusedErrorBorder: _border(danger, 2),
    );
  }

  OutlineInputBorder _border(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.r16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.muted,
    required this.danger,
    required this.label,
    required this.isRequired,
  });

  final Color muted;
  final Color danger;
  final String? label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label!,
              style: AppTokens.bodyMd.copyWith(
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
          ),
          if (isRequired)
            Text(
              ' *',
              style: AppTokens.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: danger,
              ),
            ),
        ],
      ),
    );
  }
}
