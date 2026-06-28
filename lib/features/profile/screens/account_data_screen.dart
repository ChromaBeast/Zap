import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'account_data_widgets.dart';

class AccountDataScreen extends StatefulWidget {
  const AccountDataScreen({super.key});

  @override
  State<AccountDataScreen> createState() => _AccountDataScreenState();
}

class _AccountDataScreenState extends State<AccountDataScreen> {
  final _passwordController = TextEditingController();
  final _deletePhraseController = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _deletePhraseController.dispose();
    super.dispose();
  }

  Future<void> _requestExport(UserDataExportService s) async {
    setState(() => _isBusy = true);
    try {
      await s.requestExport();
      AppToast.success('Export generated');
    } catch (e) {
      AppToast.error('Could not generate export', detail: e.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _deleteAccount(String email, String password) async {
    setState(() => _isBusy = true);
    try {
      await Zap.find<AccountDeletionService>().deleteAccountWithReauth(
        email: email,
        password: password,
      );
      AppToast.success('Account deleted');
      Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      AppToast.error('Could not delete account', detail: e.toString());
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showDeleteBottomSheet(BuildContext context, String email) {
    _passwordController.clear();
    _deletePhraseController.clear();
    AppBottomSheet.show<void>(
      context: context,
      title: 'Delete Account',
      isScrollControlled: true,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final phraseMatches = _deletePhraseController.text.trim().toUpperCase() == 'DELETE';
          final hasPassword = _passwordController.text.trim().isNotEmpty;
          final canDelete = phraseMatches && hasPassword && !_isBusy;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'This permanently deletes your account, profile, and transfer metadata. Type DELETE to unlock the final action.',
                style: AppTokens.body.copyWith(color: AppTokens.mutedTextFor(context)),
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: 'Confirmation',
                hint: 'Type DELETE',
                controller: _deletePhraseController,
                onChanged: (_) => setSheetState(() {}),
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: 'Confirm Password',
                hint: 'Enter your password',
                obscure: true,
                controller: _passwordController,
                onChanged: (_) => setSheetState(() {}),
              ),
              const SizedBox(height: AppTokens.space24),
              AppButton(
                label: 'Delete Permanently',
                variant: AppButtonVariant.destructive,
                fullWidth: true,
                isLoading: _isBusy,
                onTap: canDelete
                    ? () async {
                        Navigator.pop(context);
                        await _deleteAccount(email, _passwordController.text.trim());
                      }
                    : null,
              ),
              const SizedBox(height: AppTokens.space8),
              AppButton(
                label: 'Cancel',
                variant: AppButtonVariant.ghost,
                fullWidth: true,
                onTap: () => Navigator.pop(context),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exportService = Zap.find<UserDataExportService>();
    final auth = Zap.find<AuthService>();
    final email = auth.currentUser?.email ?? '';

    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalPurple,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: const AppAppBar(titleText: 'Account & Data'),
      body: SafeArea(
        top: false,
        child: AppSignalBuilder(() {
          final export = exportService.lastExport;
          final exportReady = export != null;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.space16,
                  AppTokens.space16,
                  AppTokens.space16,
                  AppTokens.space32,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    ExportCard(
                      isBusy: _isBusy,
                      lastExportLabel: export == null ? null : exportTimeLabel(export),
                      onRequest: _isBusy ? null : () => _requestExport(exportService),
                    ),
                    if (exportReady) ...[
                      const SizedBox(height: AppTokens.space12),
                      DownloadCard(onDownload: exportService.downloadLatestExport),
                    ],
                    const SizedBox(height: AppTokens.space24),
                    const AppSectionHeader(title: 'Danger Zone', color: AppTokens.signalRose),
                    const SizedBox(height: AppTokens.space8),
                    DeleteCard(onDelete: () => _showDeleteBottomSheet(context, email)),
                  ]),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
