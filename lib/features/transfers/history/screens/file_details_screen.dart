import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'dart:io';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/features/transfers/shared/widgets/share_content_preview.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/history/widgets/history_status_diagnostic_card.dart';

class FileDetailsScreen extends StatelessWidget {
  const FileDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = Zap.arguments as TransferHistoryTableData?;
    if (item == null) {
      return Scaffold(body: Center(child: Text(AppCopy.text('ui3bef723f'))));
    }

    final controller = Zap.find<HistoryFeatureState>();
    final metadata = controller.metadataFor(item);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTokens.raisedDark : AppTokens.raised;
    final theme = Theme.of(context);

    final path = item.filePath ?? '';
    final exists = path.isNotEmpty && File(path).existsSync();
    final status = item.status.toLowerCase();
    final isFailed = status == 'failed' ||
        status == 'cancelled' ||
        status == 'timedout' ||
        status == 'timeout';

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppCopy.text('uia2a24532')),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ResponsiveContent(
          maxWidth: 840,
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HistoryStatusDiagnosticCard(item: item, metadata: metadata),
                const SizedBox(height: 20),
                _buildSectionTitle(context, AppCopy.text('uic6ad2d39')),
                const SizedBox(height: 10),
                _buildCard(context, cardBg, [
                  _buildDetailRow(
                      context, AppCopy.text('uife07306'), item.fileName,
                      onCopy: () => _copy(item.fileName)),
                  _buildDetailRow(context, AppCopy.text('uia6478e7c'),
                      FileSizeFormatter.format(item.fileSize)),
                  _buildDetailRow(context, AppCopy.text('uid155d06d'),
                      item.fileName.split('.').last.toUpperCase()),
                  _buildDetailRow(
                    context,
                    AppCopy.text('ui84aecf35'),
                    exists
                        ? AppCopy.text('ui789c166c')
                        : AppCopy.text('ui21b18e23'),
                    valueColor:
                        exists ? AppTokens.signalGreen : AppTokens.signalRose,
                  ),
                  if (path.isNotEmpty)
                    _buildDetailRow(context, AppCopy.text('uifd6a4df1'), path,
                        isMonospace: true, onCopy: () => _copy(path)),
                ]),
                const SizedBox(height: 24),
                if (exists &&
                    metadata != null &&
                    metadata.contentKind != ShareContentKind.file) ...[
                  ShareContentPreview(path: path, kind: metadata.contentKind),
                  const SizedBox(height: 24),
                ],
                _buildSectionTitle(context, AppCopy.text('ui8f1204')),
                const SizedBox(height: 10),
                _buildCard(context, cardBg, [
                  _buildDetailRow(
                      context,
                      AppCopy.text('ui61fefc0a'),
                      item.isSender
                          ? AppCopy.text('ui1e9b3a8b')
                          : AppCopy.text('uifb1b510')),
                  _buildDetailRow(context, AppCopy.text('ui3d8e8284'),
                      item.userOrDeviceName,
                      onCopy: () => _copy(item.userOrDeviceName)),
                  _buildDetailRow(context, AppCopy.text('ui282db3b3'),
                      item.timestamp.toLocal().toString()),
                  if (metadata != null) ...[
                    _buildDetailRow(context, AppCopy.text('ui6ed44af3'),
                        metadata.routeLabel),
                    _buildDetailRow(
                        context,
                        AppCopy.text('uic2fe21db'),
                        metadata.encrypted
                            ? AppCopy.text('ui5a874e8')
                            : AppCopy.text('uic01ba290')),
                  ],
                  if (isFailed)
                    _buildAutoResumeRow(context, controller, item.id),
                ]),
                const SizedBox(height: 32),
                _buildActions(context, controller, item, metadata),
              ],
            ),
          )),
    );
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    AppToast.success(AppCopy.text('uibd385078'));
  }

  Widget _buildAutoResumeRow(
      BuildContext context, HistoryFeatureState controller, String id) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AppSignalBuilder(() {
        final isEnabled = controller.isAutoResumeEnabled(id);
        return AppToggle(
          label: AppCopy.text('uiaf6bd13a'),
          subtitle: AppCopy.text('ui53557dd'),
          value: isEnabled,
          onChanged: (_) => controller.toggleAutoResume(id),
        );
      }),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
    );
  }

  Widget _buildCard(BuildContext context, Color bg, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.05)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        itemCount: children.length,
        separatorBuilder: (_, __) => Divider(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.05),
            height: 1),
        itemBuilder: (_, index) => children[index],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value,
      {bool isMonospace = false, Color? valueColor, VoidCallback? onCopy}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: SelectableText(
                    value,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFamily: isMonospace ? 'monospace' : null,
                      color: valueColor,
                    ),
                  ),
                ),
                if (onCopy != null) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: onCopy,
                    child: Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, HistoryFeatureState controller,
      TransferHistoryTableData item, TransferHistoryMetadata? metadata) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            onTap: () => _shareProof(item, metadata),
            icon: Icons.ios_share_rounded,
            label: AppCopy.text('ui210d68ec'),
            variant: AppButtonVariant.secondary,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: AppButton(
            onTap: () async {
              await controller.resendEntry(item);
            },
            icon: Icons.refresh_rounded,
            label: AppCopy.text('ui2514b55c'),
            variant: AppButtonVariant.primary,
          ),
        ),
      ],
    );
  }

  Future<void> _shareProof(
      TransferHistoryTableData item, TransferHistoryMetadata? metadata) async {
    try {
      final payload = TransferProofExportV1(
        generatedAt: DateTime.now(),
        entries: [item],
        metadata: metadata,
      );
      await SharePlus.instance.share(
        ShareParams(
          text:
              'Zap transfer proof\n${const JsonEncoder.withIndent('  ').convert(payload.toJson())}',
        ),
      );
      AppToast.success(AppCopy.text('ui74b93237'));
    } catch (e) {
      AppToast.error(AppCopy.text('ui2094b3ad'), detail: e.toString());
    }
  }
}
