import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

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
    _deletePhraseController.clear();
    ZapBottomSheet.show<void>(
      context: context,
      title: 'Delete Account',
      isScrollControlled: true,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          final phraseMatches =
              _deletePhraseController.text.trim().toUpperCase() == 'DELETE';
          final hasPassword = _passwordController.text.trim().isNotEmpty;
          final canDelete = phraseMatches && hasPassword && !_isBusy;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'This permanently deletes your account, profile, and transfer metadata. Type DELETE to unlock the final action.',
                style: ZapTokens.body.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Confirmation',
                hint: 'Type DELETE',
                controller: _deletePhraseController,
                onChanged: (_) => setSheetState(() {}),
              ),
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Confirm Password',
                hint: 'Enter your password',
                obscure: true,
                controller: _passwordController,
                onChanged: (_) => setSheetState(() {}),
              ),
              const SizedBox(height: ZapTokens.space24),
              ZapButton(
                label: 'Delete Permanently',
                variant: ZapButtonVariant.destructive,
                fullWidth: true,
                isLoading: _isBusy,
                onTap: canDelete
                    ? () async {
                        Navigator.pop(context);
                        await _deleteAccount(
                          email,
                          _passwordController.text.trim(),
                        );
                      }
                    : null,
              ),
              const SizedBox(height: ZapTokens.space8),
              ZapButton(
                label: 'Cancel',
                variant: ZapButtonVariant.ghost,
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

    return ZapScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: const ZapAppBar(titleText: 'Account & Data'),
      body: SafeArea(
        top: false,
        child: AppSignalBuilder(() {
          final export = exportService.lastExport;
          final exportReady = export != null;

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  ZapTokens.space16,
                  ZapTokens.space16,
                  ZapTokens.space16,
                  ZapTokens.space32,
                ),
                sliver: SliverList.list(
                  children: [
                    _ExportCard(
                      isBusy: _isBusy,
                      lastExportLabel:
                          export == null ? null : _exportTimeLabel(export),
                      onRequest:
                          _isBusy ? null : () => _requestExport(exportService),
                    ),
                    if (exportReady) ...[
                      const SizedBox(height: ZapTokens.space12),
                      _DownloadCard(
                          onDownload: exportService.downloadLatestExport),
                    ],
                    const SizedBox(height: ZapTokens.space24),
                    const ZapSectionHeader(
                      title: 'Danger Zone',
                      color: ZapTokens.signalRose,
                    ),
                    _DeleteCard(
                        onDelete: () => _showDeleteBottomSheet(context, email)),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

String? _exportTimeLabel(Map<String, dynamic> export) {
  final raw =
      export['createdAt'] ?? export['generatedAt'] ?? export['timestamp'];
  if (raw == null) return 'recently';
  final parsed = DateTime.tryParse(raw.toString());
  if (parsed == null) return raw.toString();
  return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
}

class _ExportCard extends StatelessWidget {
  final bool isBusy;
  final String? lastExportLabel;
  final VoidCallback? onRequest;

  const _ExportCard({
    required this.isBusy,
    required this.lastExportLabel,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Your Data',
            style:
                ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            'Generate a package containing your account settings and transfer metadata statistics.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          if (lastExportLabel != null) ...[
            const SizedBox(height: ZapTokens.space12),
            Text(
              'Last requested $lastExportLabel',
              style: ZapTokens.label.copyWith(
                color: ZapTokens.tertiaryTextFor(context),
              ),
            ),
          ],
          const SizedBox(height: ZapTokens.space16),
          ZapButton(
            label: 'Request Export',
            variant: ZapButtonVariant.secondary,
            isLoading: isBusy,
            onTap: onRequest,
          ),
        ],
      ),
    );
  }
}

class _DownloadCard extends StatelessWidget {
  final VoidCallback onDownload;

  const _DownloadCard({required this.onDownload});

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      glow: ZapTokens.signalGreen,
      child: Row(
        children: [
          const ZapStatusBadge(
              status: ZapStatus.success, label: 'Export Ready'),
          const Spacer(),
          ZapButton(
            label: 'Download',
            icon: Icons.download_rounded,
            onTap: onDownload,
          ),
        ],
      ),
    );
  }
}

class _DeleteCard extends StatelessWidget {
  final VoidCallback onDelete;

  const _DeleteCard({required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return ZapCard(
      glow: ZapTokens.signalRose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Delete Account',
            style:
                ZapTokens.titleMd.copyWith(color: ZapTokens.textFor(context)),
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            'Once you delete your account, there is no going back.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          ZapButton(
            label: 'Delete Account',
            variant: ZapButtonVariant.destructive,
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}
