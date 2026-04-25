import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class AccountDataScreen extends StatefulWidget {
  const AccountDataScreen({super.key});

  @override
  State<AccountDataScreen> createState() => _AccountDataScreenState();
}

class _AccountDataScreenState extends State<AccountDataScreen> {
  final _passwordController = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exportService = Get.find<UserDataExportService>();
    final auth = Get.find<AuthService>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: CustomAppBar(
                  title: 'Account & Data',
                  implyLeading: true,
                ),
              ),
              Expanded(
                child: ResponsiveContent(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
                    children: [
                      ListTile(
                        title: const Text('Request Data Export'),
                        subtitle: const Text(
                          'Generate a package with your account and transfer metadata.',
                        ),
                        trailing: FilledButton(
                          onPressed: _isBusy
                              ? null
                              : () => _requestExport(exportService),
                          child: const Text('Generate'),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Download Latest Export'),
                        subtitle: const Text(
                          'Share or save the last generated export package.',
                        ),
                        trailing: OutlinedButton(
                          onPressed: _isBusy
                              ? null
                              : exportService.downloadLatestExport,
                          child: const Text('Download'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm password to delete account',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonal(
                        onPressed: _isBusy
                            ? null
                            : () => _deleteAccount(
                                  email: auth.currentUser?.email ?? '',
                                ),
                        child: const Text('Delete Account'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _requestExport(UserDataExportService service) async {
    setState(() => _isBusy = true);
    try {
      await service.requestExport();
      AppToast.success('Export generated');
    } catch (e) {
      AppToast.error('Could not generate export', detail: e.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _deleteAccount({required String email}) async {
    if (email.trim().isEmpty) {
      AppToast.error('Email unavailable');
      return;
    }
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      AppToast.info('Enter your password to continue');
      return;
    }
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'This action is permanent and removes your account data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isBusy = true);
    try {
      await Get.find<AccountDeletionService>().deleteAccountWithReauth(
        email: email,
        password: password,
      );
      AppToast.success('Account deleted');
    } catch (e) {
      AppToast.error('Could not delete account', detail: e.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
