import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_text_field.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';
import 'package:zap/app/routes/app_routes.dart';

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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final hasPassword = _passwordController.text.trim().isNotEmpty;
            return ZapBottomSheet(
              title: 'Confirm Delete Account',
              actions: [
                ZapButton(
                  label: 'Cancel',
                  variant: ZapButtonVariant.ghost,
                  onTap: () => Navigator.pop(context),
                ),
                ZapButton(
                  label: 'Delete Permanently',
                  variant: ZapButtonVariant.destructive,
                  isLoading: _isBusy,
                  onTap: hasPassword && !_isBusy
                      ? () async {
                          Navigator.pop(context);
                          await _deleteAccount(email, _passwordController.text.trim());
                        }
                      : null,
                ),
              ],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Warning: This action is irreversible. All your transfer history and account information will be permanently deleted.',
                    style: AppTextStyles.bodyMedium.copyWith(color: AppColors.getTextSecondary(context)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ZapTextField(
                    label: 'Confirm Password',
                    hint: 'Enter your password',
                    obscure: true,
                    controller: _passwordController,
                    onChanged: (_) => setSheetState(() {}),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final exportService = Zap.find<UserDataExportService>();
    final auth = Zap.find<AuthService>();
    final email = auth.currentUser?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.getSurfaceAlt(context),
      appBar: const ZapAppBar(titleText: 'Account & Data'),
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ResponsiveContent(
                  child: AppSignalBuilder(() {
                    final exportReady = exportService.lastExport != null;
                    return ListView(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      children: [
                        Text('Export Data', style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        ZapCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Generate a package containing your account settings and transfer metadata statistics.',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.getTextSecondary(context)),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              ZapButton(
                                label: 'Request Export',
                                variant: ZapButtonVariant.primary,
                                isLoading: _isBusy,
                                onTap: _isBusy ? null : () => _requestExport(exportService),
                              ),
                            ],
                          ),
                        ),
                        if (exportReady) ...[
                          const SizedBox(height: AppSpacing.sm),
                          ZapCard(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Export Ready', style: AppTextStyles.titleMedium),
                                    Text('Latest package generated', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.getTextSecondary(context))),
                                  ],
                                ),
                                ZapButton(
                                  label: 'Download',
                                  variant: ZapButtonVariant.secondary,
                                  icon: Icons.download_rounded,
                                  onTap: exportService.downloadLatestExport,
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        Text('Security', style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        ZapCard(
                          padding: EdgeInsets.zero,
                          child: ZapListTile(
                            leading: Icon(Icons.lock_reset_rounded, color: AppColors.primary),
                            title: 'Change Password',
                            subtitle: 'Reset password via email verification link',
                            trailing: Icon(Icons.chevron_right_rounded, color: AppColors.getTextSecondary(context)),
                            onTap: () => Zap.toNamed(AppRoutes.forgotPassword),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Danger Zone', style: AppTextStyles.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        ZapCard(
                          borderColor: AppColors.error.withValues(alpha: 0.3),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Once you delete your account, there is no going back. Please be absolutely certain.',
                                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.getTextSecondary(context)),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              ZapButton(
                                label: 'Delete My Account',
                                variant: ZapButtonVariant.destructive,
                                onTap: () => _showDeleteBottomSheet(context, email),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
