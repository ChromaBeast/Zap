import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/core/widgets/keyboard_safe_target.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/features/auth/utils/password_strength.dart';
import 'package:zap/features/auth/widgets/signup_actions.dart';
import 'package:zap/features/auth/widgets/signup_identity_fields.dart';
import 'package:zap/features/auth/widgets/signup_password_fields.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';
import 'package:zap/shared/state/zap.dart';

class SignupForm extends StatefulWidget {
  const SignupForm({super.key, this.handleService});

  final AccountHandleOperations? handleService;

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _nameController = TextEditingController();
  final _handleController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameFocus = FocusNode();
  final _handleFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  final _confirmKey = GlobalKey<FormFieldState<String>>();
  final _actionsKey = GlobalKey();
  final _strength = ValueNotifier<double>(0);
  bool _isLoading = false,
      _agreeTerms = false,
      _handleAvailable = false,
      _handleSearchEnabled = true,
      _accountCreated = false;
  late final AccountHandleOperations _handleService;

  @override
  void initState() {
    super.initState();
    _handleService = widget.handleService ?? AccountHandleService();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    for (final c in [
      _nameController,
      _handleController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      c.dispose();
    }
    for (final f in [
      _nameFocus,
      _handleFocus,
      _emailFocus,
      _passwordFocus,
      _confirmFocus,
    ]) {
      f.dispose();
    }
    _strength.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    _strength.value = calculatePasswordStrength(_passwordController.text);
    if (_confirmPasswordController.text.isNotEmpty) {
      _confirmKey.currentState?.validate();
    }
  }

  void _onHandleAvailabilityChanged(bool available) {
    if (mounted && _handleAvailable != available) {
      setState(() => _handleAvailable = available);
    }
  }

  /// Done on the last field: with the terms box unticked, show the field
  /// errors and bring the box into view instead of a toast about a box the
  /// keyboard hides.
  void _onLastFieldSubmitted() {
    if (_agreeTerms) {
      _handleSignup();
    } else {
      _formKey.currentState?.validate();
    }
    // Either way the errors may push the actions down, so bring them back.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final actions = _actionsKey.currentContext;
      if (actions == null || !actions.mounted) return;
      Scrollable.ensureVisible(
        actions,
        duration: AppMotion.moveFor(actions, AppMotion.normal),
        curve: AppMotion.ease,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreeTerms) {
      AppToast.error(AppCopy.text('ui2e6acad'),
          detail: AppCopy.text('ui909885ac'));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final auth = Zap.find<AuthService>();
      if (!_accountCreated) {
        await auth.createUserWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text,
        );
        _accountCreated = true;
      }
      TextInput.finishAutofillContext();
      await auth.updateDisplayName(_nameController.text.trim());
      await _handleService.claim(
        handle: _handleController.text.trim(),
        displayName: _nameController.text.trim(),
        handleSearchEnabled: _handleSearchEnabled,
      );
      try {
        await auth.sendEmailVerification();
        if (mounted) AppToast.success(AppCopy.text('uid0c9f614'));
      } catch (e) {
        // The verify screen that follows offers Resend; keep a breadcrumb so
        // a delivery problem shows up in Crashlytics instead of vanishing.
        Zap.log('Verification email not sent: ${e.runtimeType}');
      }
      await Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      if (mounted) {
        if (e is ZapCallableException &&
            (e.code == 'already-exists' || e.code == 'failed-precondition')) {
          AppToast.error(AppCopy.text('uif074a3a2'),
              detail: AppCopy.text('ui1086715'));
          _onHandleAvailabilityChanged(false);
          return;
        }
        final f = authFeedbackMessage(e,
            fallbackTitle: AppCopy.text('uicd97d886'),
            fallbackDetail: AppCopy.text('ui743c7de0'));
        AppToast.error(f.title, detail: f.detail);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SignupIdentityFields(
              nameController: _nameController,
              handleController: _handleController,
              emailController: _emailController,
              nameFocus: _nameFocus,
              handleFocus: _handleFocus,
              emailFocus: _emailFocus,
              passwordFocus: _passwordFocus,
              onHandleAvailabilityChanged: _onHandleAvailabilityChanged,
              handleSearchEnabled: _handleSearchEnabled,
              onSearchEnabledChanged: (val) =>
                  setState(() => _handleSearchEnabled = val),
              handleService: _handleService,
            ),
            const SizedBox(height: 14),
            SignupPasswordFields(
              passwordController: _passwordController,
              confirmPasswordController: _confirmPasswordController,
              passwordFocus: _passwordFocus,
              confirmFocus: _confirmFocus,
              confirmKey: _confirmKey,
              strength: _strength,
              onSubmit: _onLastFieldSubmitted,
            ),
            const SizedBox(height: 14),
            KeyboardSafeTarget(
              focusNode: _confirmFocus,
              child: SignupActions(
                key: _actionsKey,
                agreeTerms: _agreeTerms,
                onAgreeTermsChanged: (v) => setState(() => _agreeTerms = v),
                isLoading: _isLoading,
                canSubmit: _handleAvailable,
                onSubmit: _handleSignup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
