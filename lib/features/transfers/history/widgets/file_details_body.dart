import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/history/widgets/file_details_hero.dart';
import 'package:zap/features/transfers/history/widgets/file_details_parts.dart';
import 'package:zap/features/transfers/history/widgets/history_status_diagnostic_card.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/widgets/share_content_preview.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

/// File details content shared by the mobile details screen and the desktop
/// History detail pane.
class FileDetailsBody extends StatelessWidget {
  const FileDetailsBody({
    super.key,
    required this.item,
    this.padding = const EdgeInsets.all(AppTokens.space20),
  });

  final TransferHistoryTableData item;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final metadata = controller.metadataFor(item);
    final path = item.filePath ?? '';
    final exists = path.isNotEmpty && File(path).existsSync();
    final status = item.status.toLowerCase();
    final isFailed = status == 'failed' ||
        status == 'cancelled' ||
        status == 'timedout' ||
        status == 'timeout';

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FileDetailsHero(item: item, metadata: metadata),
          // The hero carries status and route; the diagnostic card adds the
          // failure/cancel explanation when there is one.
          if (status != 'completed' || (metadata?.detail ?? '').isNotEmpty) ...[
            const SizedBox(height: AppTokens.space12),
            HistoryStatusDiagnosticCard(item: item, metadata: metadata),
          ],
          const SizedBox(height: AppTokens.space20),
          FileDetailsSection(title: AppCopy.text('uic6ad2d39'), children: [
            FileDetailRow(
                label: AppCopy.text('uife07306'),
                value: item.fileName,
                onCopy: () => _copy(item.fileName)),
            FileDetailRow(
                label: AppCopy.text('uia6478e7c'),
                value: FileSizeFormatter.format(item.fileSize)),
            FileDetailRow(
                label: AppCopy.text('uid155d06d'),
                value: item.fileName.split('.').last.toUpperCase()),
            FileDetailRow(
              label: AppCopy.text('ui84aecf35'),
              value: exists
                  ? AppCopy.text('ui789c166c')
                  : AppCopy.text('ui21b18e23'),
              valueColor: exists
                  ? AppTokens.successFor(context)
                  : AppTokens.dangerFor(context),
            ),
            if (path.isNotEmpty)
              FileDetailRow(
                  label: AppCopy.text('uifd6a4df1'),
                  value: path,
                  isMonospace: true,
                  onCopy: () => _copy(path)),
          ]),
          const SizedBox(height: AppTokens.space24),
          if (exists &&
              metadata != null &&
              metadata.contentKind != ShareContentKind.file) ...[
            ShareContentPreview(path: path, kind: metadata.contentKind),
            const SizedBox(height: AppTokens.space24),
          ],
          FileDetailsSection(title: AppCopy.text('ui8f1204'), children: [
            FileDetailRow(
                label: AppCopy.text('ui61fefc0a'),
                value: item.isSender
                    ? AppCopy.text('ui1e9b3a8b')
                    : AppCopy.text('uifb1b510')),
            FileDetailRow(
                label: AppCopy.text('ui3d8e8284'),
                value: item.userOrDeviceName,
                onCopy: () => _copy(item.userOrDeviceName)),
            FileDetailRow(
                label: AppCopy.text('ui282db3b3'),
                value: item.timestamp.toLocal().toString()),
            if (metadata != null) ...[
              FileDetailRow(
                  label: AppCopy.text('ui6ed44af3'),
                  value: metadata.routeLabel),
              FileDetailRow(
                  label: AppCopy.text('uic2fe21db'),
                  value: metadata.encrypted
                      ? AppCopy.text('ui5a874e8')
                      : AppCopy.text('uic01ba290')),
            ],
            if (isFailed) _buildAutoResumeRow(controller, item.id),
          ]),
          const SizedBox(height: AppTokens.space32),
          _buildActions(controller, metadata),
        ],
      ),
    );
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    AppToast.success(AppCopy.text('uibd385078'));
  }

  Widget _buildAutoResumeRow(HistoryFeatureState controller, String id) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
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

  Widget _buildActions(
      HistoryFeatureState controller, TransferHistoryMetadata? metadata) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            onTap: () => _shareProof(metadata),
            icon: Icons.ios_share_rounded,
            label: AppCopy.text('ui210d68ec'),
            variant: AppButtonVariant.secondary,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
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

  Future<void> _shareProof(TransferHistoryMetadata? metadata) async {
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
