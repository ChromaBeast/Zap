import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/widgets/handle_availability_field.dart';

class HandleSetupFields extends StatelessWidget {
  const HandleSetupFields({
    super.key,
    required this.controller,
    required this.onAvailabilityChanged,
    required this.handleSearchEnabled,
    required this.onSearchEnabledChanged,
    this.service,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
    this.enabled = true,
  });

  final TextEditingController controller;
  final ValueChanged<bool> onAvailabilityChanged;
  final bool handleSearchEnabled;
  final ValueChanged<bool> onSearchEnabledChanged;
  final AccountHandleOperations? service;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HandleAvailabilityField(
          controller: controller,
          onAvailabilityChanged: onAvailabilityChanged,
          service: service,
          focusNode: focusNode,
          textInputAction: textInputAction,
          onFieldSubmitted: onFieldSubmitted,
        ),
        const SizedBox(height: AppTokens.space16),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r16),
          ),
          child: AppToggle(
            value: handleSearchEnabled,
            onChanged: enabled ? onSearchEnabledChanged : null,
            label: AppCopy.text('ui56a785a9'),
            subtitle: AppCopy.text('uid450faf4'),
          ),
        ),
      ],
    );
  }
}
