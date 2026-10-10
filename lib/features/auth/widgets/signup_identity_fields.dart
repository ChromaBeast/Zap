import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
import 'package:zap/features/auth/widgets/handle_setup_fields.dart';

class SignupIdentityFields extends StatelessWidget {
  const SignupIdentityFields({
    super.key,
    required this.nameController,
    required this.handleController,
    required this.emailController,
    required this.nameFocus,
    required this.handleFocus,
    required this.emailFocus,
    required this.passwordFocus,
    required this.onHandleAvailabilityChanged,
    required this.handleSearchEnabled,
    required this.onSearchEnabledChanged,
    this.handleService,
  });

  final TextEditingController nameController;
  final TextEditingController handleController;
  final TextEditingController emailController;
  final FocusNode nameFocus;
  final FocusNode handleFocus;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final ValueChanged<bool> onHandleAvailabilityChanged;
  final bool handleSearchEnabled;
  final ValueChanged<bool> onSearchEnabledChanged;
  final AccountHandleOperations? handleService;

  @override
  Widget build(BuildContext context) {
    final iconColor = AppTokens.mutedTextFor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(
          label: AppCopy.text('ui9010932f'),
          isRequired: true,
          hint: AppCopy.text('ui45e079f8'),
          controller: nameController,
          focusNode: nameFocus,
          prefixIcon: Icon(LucideIcons.user, size: 18, color: iconColor),
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onFieldSubmitted: (_) => handleFocus.requestFocus(),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? AppCopy.text('ui55f3e10b')
              : null,
        ),
        const SizedBox(height: AppTokens.space16),
        HandleSetupFields(
          controller: handleController,
          focusNode: handleFocus,
          onAvailabilityChanged: onHandleAvailabilityChanged,
          handleSearchEnabled: handleSearchEnabled,
          onSearchEnabledChanged: onSearchEnabledChanged,
          service: handleService,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => emailFocus.requestFocus(),
        ),
        const SizedBox(height: AppTokens.space16),
        AuthTextField(
          label: AppCopy.text('ui43352167'),
          isRequired: true,
          hint: AppCopy.text('ui94e61966'),
          controller: emailController,
          focusNode: emailFocus,
          prefixIcon: Icon(LucideIcons.mail, size: 18, color: iconColor),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newUsername, AutofillHints.email],
          onFieldSubmitted: (_) => passwordFocus.requestFocus(),
          validator: (v) => (v == null || !v.contains('@'))
              ? AppCopy.text('uib3bf70c')
              : null,
        ),
      ],
    );
  }
}
