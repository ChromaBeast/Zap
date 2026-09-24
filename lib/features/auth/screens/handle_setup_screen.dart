import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/handle_availability_field.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';
import 'package:zap/shared/state/zap.dart';

class HandleSetupScreen extends StatefulWidget {
  const HandleSetupScreen({super.key});

  @override
  State<HandleSetupScreen> createState() => _HandleSetupScreenState();
}

class _HandleSetupScreenState extends State<HandleSetupScreen> {
  final _handleController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _service = AccountHandleService();
  bool _handleAvailable = false;
  bool _handleSearchEnabled = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _handleController.dispose();
    super.dispose();
  }

  Future<void> _claimHandle() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      final user = Zap.find<AuthService>().currentUser;
      await _service.claim(
        handle: _handleController.text.trim(),
        displayName: user?.displayName,
        handleSearchEnabled: _handleSearchEnabled,
      );
      if (!mounted) return;
      AppToast.success('Username saved');
      await Zap.offAllNamed(AppRoutes.navigation);
    } catch (error) {
      if (!mounted) return;
      if (error is ZapCallableException &&
          (error.code == 'already-exists' ||
              error.code == 'failed-precondition')) {
        setState(() => _handleAvailable = false);
        AppToast.error(
          'Username no longer available',
          detail: 'Choose another username and try again.',
        );
      } else {
        AppToast.error(
          'Could not save username',
          detail: 'Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Choose your username',
      subtitle: 'A unique username lets friends find you in Zap.',
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HandleAvailabilityField(
              controller: _handleController,
              service: _service,
              onAvailabilityChanged: (available) {
                if (mounted && _handleAvailable != available) {
                  setState(() => _handleAvailable = available);
                }
              },
            ),
            const SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Let people find me by username',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppTokens.space4),
                      Text(
                        'This setting is separate from email search and can be changed later.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _handleSearchEnabled,
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _handleSearchEnabled = value),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space24),
            AuthButton(
              label: 'Continue',
              isLoading: _isSaving,
              onTap: _handleAvailable && !_isSaving ? _claimHandle : null,
            ),
          ],
        ),
      ),
    );
  }
}
