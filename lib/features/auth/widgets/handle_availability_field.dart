import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';

class HandleAvailabilityField extends StatefulWidget {
  const HandleAvailabilityField({
    super.key,
    required this.controller,
    required this.onAvailabilityChanged,
    this.service,
  });

  final TextEditingController controller;
  final ValueChanged<bool> onAvailabilityChanged;
  final AccountHandleOperations? service;

  @override
  State<HandleAvailabilityField> createState() =>
      _HandleAvailabilityFieldState();
}

class _HandleAvailabilityFieldState extends State<HandleAvailabilityField> {
  AccountHandleService? _defaultService;
  Timer? _debounce;
  int _generation = 0;
  bool _checking = false;
  bool _available = false;
  String _message = '3–20 letters, numbers, or underscores';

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
    if (!AccountHandleService.isValid(value)) {
      setState(() {
        _checking = false;
        _available = false;
        _message = '3–20 letters, numbers, or underscores';
      });
      return;
    }

    setState(() {
      _checking = true;
      _available = false;
      _message = 'Checking availability…';
    });
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final available = await _service.isAvailable(value);
        if (!mounted || generation != _generation) return;
        setState(() {
          _checking = false;
          _available = available;
          _message = available ? 'Available' : 'That handle is taken';
        });
        widget.onAvailabilityChanged(available);
      } catch (_) {
        if (!mounted || generation != _generation) return;
        setState(() {
          _checking = false;
          _available = false;
          _message = 'Could not check. Try again.';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusColor =
        _available ? AppTokens.signalGreen : AppTokens.tertiaryTextFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthTextField(
          label: 'Username',
          isRequired: true,
          hint: 'your_handle',
          controller: widget.controller,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          prefixIcon: Text(
            '@',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          validator: (value) {
            if (!AccountHandleService.isValid(value ?? '')) {
              return 'Use 3–20 letters, numbers, or underscores';
            }
            if (!_available) return 'Choose an available username';
            return null;
          },
          onChanged: _check,
        ),
        const SizedBox(height: AppTokens.space8),
        Row(
          children: [
            if (_checking)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(
                _available ? Icons.check_circle_rounded : Icons.info_outline,
                size: 16,
                color: statusColor,
              ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _message,
                style: AppTokens.bodyMd.copyWith(color: statusColor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
