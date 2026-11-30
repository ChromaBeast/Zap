import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';

enum HandleAvailabilityStatus {
  idle,
  checking,
  available,
  taken,
  invalid,
  error,
}

class HandleAvailabilityField extends StatefulWidget {
  const HandleAvailabilityField({
    super.key,
    required this.controller,
    required this.onAvailabilityChanged,
    this.service,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<bool> onAvailabilityChanged;
  final AccountHandleOperations? service;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<HandleAvailabilityField> createState() =>
      _HandleAvailabilityFieldState();
}

class _HandleAvailabilityFieldState extends State<HandleAvailabilityField> {
  AccountHandleService? _defaultService;
  Timer? _debounce;
  int _generation = 0;
  HandleAvailabilityStatus _status = HandleAvailabilityStatus.idle;
  String _message = AppCopy.text('uid36ed6cc');

  AccountHandleOperations get _service =>
      widget.service ?? (_defaultService ??= AccountHandleService());

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _check(String value) async {
    _debounce?.cancel();
    final generation = ++_generation;
    widget.onAvailabilityChanged(false);

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _status = HandleAvailabilityStatus.idle;
        _message = '3–20 letters, numbers, or underscores';
      });
      return;
    }

    if (!AccountHandleService.isValid(trimmed)) {
      setState(() {
        _status = HandleAvailabilityStatus.invalid;
        _message =
            'Usernames can only contain letters, numbers, and underscores (3-20 chars)';
      });
      return;
    }

    setState(() {
      _status = HandleAvailabilityStatus.checking;
      _message = 'Checking...';
    });

    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final available = await _service.isAvailable(trimmed);
        if (!mounted || generation != _generation) return;
        setState(() {
          _status = available
              ? HandleAvailabilityStatus.available
              : HandleAvailabilityStatus.taken;
          _message = available ? 'Available' : 'That handle is taken';
        });
        widget.onAvailabilityChanged(available);
      } catch (_) {
        if (!mounted || generation != _generation) return;
        setState(() {
          _status = HandleAvailabilityStatus.error;
          _message = 'Could not check availability. Try again.';
        });
      }
    });
  }

  (IconData, Color) _statusVisuals(BuildContext context) {
    return switch (_status) {
      HandleAvailabilityStatus.available => (
          LucideIcons.circle_check,
          AppTokens.successFor(context),
        ),
      HandleAvailabilityStatus.taken || HandleAvailabilityStatus.invalid => (
          LucideIcons.circle_x,
          AppTokens.dangerFor(context),
        ),
      HandleAvailabilityStatus.error => (
          LucideIcons.triangle_exclamation_point,
          AppTokens.isDark(context)
              ? AppTokens.signalAmber
              : AppTokens.warningStrong,
        ),
      HandleAvailabilityStatus.checking || HandleAvailabilityStatus.idle => (
          LucideIcons.info,
          AppTokens.tertiaryTextFor(context),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final visuals = _statusVisuals(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: AppCopy.text('ui1c08d4d9'),
          isRequired: true,
          hint: AppCopy.text('uic6127a81'),
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: TextInputType.text,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          prefixIcon: Text(
            '@',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          validator: (value) {
            final trimmed = value?.trim() ?? '';
            if (!AccountHandleService.isValid(trimmed)) {
              return AppCopy.text('ui373bfc47');
            }
            if (_status != HandleAvailabilityStatus.available) {
              return AppCopy.text('uiacf22070');
            }
            return null;
          },
          onChanged: _check,
        ),
        const SizedBox(height: AppTokens.space8),
        Semantics(
          liveRegion: true,
          label: _message,
          // The label already carries the status; the spinner must not add
          // a stray "0%" value.
          excludeSemantics: true,
          child: Row(
            children: [
              if (_status == HandleAvailabilityStatus.checking)
                const AppProgressIndicator(
                  size: 14,
                  strokeWidth: 2,
                )
              else
                Icon(
                  visuals.$1,
                  size: 16,
                  color: visuals.$2,
                ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _message,
                  style: AppTokens.bodyMd.copyWith(
                    fontWeight: FontWeight.w500,
                    color: visuals.$2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
