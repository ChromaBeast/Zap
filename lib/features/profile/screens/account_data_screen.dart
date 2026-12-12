import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/widgets/settings/settings_section_label.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'account_data_widgets.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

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
      AppToast.success(AppCopy.text('ui5bce1716'));
    } catch (e) {
      AppToast.error(AppCopy.text('ui2ffbfcdc'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
      AppToast.success(AppCopy.text('ui9c9a92a1'));
      Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      AppToast.error(AppCopy.text('ui644e46a1'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  void _showDeleteBottomSheet(BuildContext context, String email) {
    _passwordController.clear();
    _deletePhraseController.clear();
    final deletePhrase = AppCopy.text('uiDeleteConfirmPhrase');
    AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('ui76a85421'),
      isScrollControlled: true,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final phraseMatches =
              _deletePhraseMatches(_deletePhraseController.text, deletePhrase);
          final hasPassword = _passwordController.text.isNotEmpty;
          final canDelete = phraseMatches && hasPassword && !_isBusy;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppCopy.text('uiDeleteAccountConfirmBody', [deletePhrase]),
                style: AppTokens.body
                    .copyWith(color: AppTokens.mutedTextFor(context)),
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: AppCopy.text('ui5a7b4d74'),
                hint: AppCopy.text('uiTypePhrase', [deletePhrase]),
                controller: _deletePhraseController,
                onChanged: (_) => setSheetState(() {}),
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: AppCopy.text('ui5ad9dc20'),
                hint: AppCopy.text('ui7b5830fd'),
                obscure: true,
                controller: _passwordController,
                onChanged: (_) => setSheetState(() {}),
              ),
              const SizedBox(height: AppTokens.space24),
              AppButton(
                label: AppCopy.text('uid8100383'),
                variant: AppButtonVariant.destructive,
                fullWidth: true,
                isLoading: _isBusy,
                onTap: canDelete
                    ? () async {
                        Navigator.pop(context);
                        await _deleteAccount(email, _passwordController.text);
                      }
                    : null,
              ),
              const SizedBox(height: AppTokens.space8),
              AppButton(
                label: AppCopy.text('ui35afca3b'),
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
      ambient: AmbientMode.none,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
          contentMaxWidth: 840, titleText: AppCopy.text('ui40192f12')),
      body: SafeArea(
        top: false,
        child: AppSignalBuilder(() {
          final export = exportService.lastExport;
          final exportReady = export != null;

          return ResponsiveContent(
              maxWidth: 840,
              padding: EdgeInsets.zero,
              child: CustomScrollView(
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
                          lastExportLabel:
                              export == null ? null : exportTimeLabel(export),
                          onRequest: _isBusy
                              ? null
                              : () => _requestExport(exportService),
                        ),
                        if (exportReady) ...[
                          const SizedBox(height: AppTokens.space12),
                          DownloadCard(
                              onDownload: exportService.downloadLatestExport),
                        ],
                        const SizedBox(height: AppTokens.space24),
                        SettingsSectionLabel(
                          AppCopy.text('ui68ed19b4'),
                          color: AppTokens.dangerFor(context),
                        ),
                        const SizedBox(height: AppTokens.space8),
                        DeleteCard(
                            onDelete: () =>
                                _showDeleteBottomSheet(context, email)),
                      ]),
                    ),
                  ),
                ],
              ));
        }),
      ),
    );
  }
}

/// True when [typed] is the localized delete phrase (any case) or the English
/// "DELETE", which stays accepted for people who learned it that way.
bool _deletePhraseMatches(String typed, String localizedPhrase) {
  final input = typed.trim().toUpperCase();
  return input == localizedPhrase.trim().toUpperCase() || input == 'DELETE';
}
