import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/handle_setup_fields.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';
import 'package:zap/shared/state/zap.dart';

class HandleSetupScreen extends StatefulWidget {
  const HandleSetupScreen({super.key, this.handleService});

  final AccountHandleOperations? handleService;

  @override
  State<HandleSetupScreen> createState() => _HandleSetupScreenState();
}

class _HandleSetupScreenState extends State<HandleSetupScreen> {
  final _handleController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late final _service = widget.handleService ?? AccountHandleService();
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
      AppToast.success(AppCopy.text('ui16437fb6'));
      await Zap.offAllNamed(AppRoutes.navigation);
    } catch (error) {
      if (!mounted) return;
      if (error is ZapCallableException &&
          (error.code == 'already-exists' ||
              error.code == 'failed-precondition')) {
        setState(() => _handleAvailable = false);
        AppToast.error(
          AppCopy.text('uif074a3a2'),
          detail: AppCopy.text('ui1086715'),
        );
      } else {
        AppToast.error(
          AppCopy.text('uife04fc0'),
          detail: AppCopy.text('ui48ef35cc'),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: AppCopy.text('uiddea5a0d'),
      subtitle: AppCopy.text('uif86cc04a'),
      heroIcon: LucideIcons.user,
      heroTone: AppTokens.isDark(context)
          ? AppTokens.signalPurple
          : AppTokens.friendStrong,
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HandleSetupFields(
              controller: _handleController,
              service: _service,
              handleSearchEnabled: _handleSearchEnabled,
              onSearchEnabledChanged: (value) =>
                  setState(() => _handleSearchEnabled = value),
              onAvailabilityChanged: (available) {
                if (mounted && _handleAvailable != available) {
                  setState(() => _handleAvailable = available);
                }
              },
              enabled: !_isSaving,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (_handleAvailable && !_isSaving) _claimHandle();
              },
            ),
            const SizedBox(height: AppTokens.space32),
            AuthButton(
              icon: Icon(
                AppDirectionalIcons.arrowRight,
                size: 20,
                color: _handleAvailable && !_isSaving
                    ? Colors.white
                    : AppTokens.mutedTextFor(context),
              ),
              label: AppCopy.text('uiab43d664'),
              isLoading: _isSaving,
              onTap: _handleAvailable && !_isSaving ? _claimHandle : null,
            ),
          ],
        ),
      ),
    );
  }
}
