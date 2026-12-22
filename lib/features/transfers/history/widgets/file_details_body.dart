import 'package:zap/shared/utils/locale_format.dart';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/history/widgets/file_details_hero.dart';
import 'package:zap/features/transfers/history/widgets/file_details_parts.dart';
import 'package:zap/features/transfers/history/widgets/file_exists_builder.dart';
import 'package:zap/features/transfers/history/widgets/history_file_icon.dart';
import 'package:zap/features/transfers/history/widgets/history_status_diagnostic_card.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/widgets/share_content_preview.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    return FileExistsBuilder(
      path: item.filePath,
      // Unknown while the first check runs; assume present to avoid a flash
      // of the "missing" state for the common case.
      builder: (context, exists) => _buildBody(context, exists ?? true),
    );
  }

  Widget _buildBody(BuildContext context, bool exists) {
    final controller = Zap.find<HistoryFeatureState>();
    final metadata = controller.metadataFor(item);
    final path = item.filePath ?? '';
    final outcome = historyOutcomeForEntry(item, metadata: metadata);
    final isFailed = outcome?.isRetryable ?? false;

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FileDetailsHero(item: item, metadata: metadata),
          // The hero carries status and route; the diagnostic card adds the
          // failure/cancel explanation when there is one.
          if (outcome != TransferOutcome.completed ||
              (metadata?.detail ?? '').isNotEmpty) ...[
            const SizedBox(height: AppTokens.space12),
            HistoryStatusDiagnosticCard(item: item, metadata: metadata),
          ],
          const SizedBox(height: AppTokens.space20),
          _FileInfoSection(
            path: path,
            exists: exists,
            item: item,
            copy: _copy,
          ),
          const SizedBox(height: AppTokens.space24),
          if (exists &&
              metadata != null &&
              metadata.contentKind != ShareContentKind.file) ...[
            ShareContentPreview(path: path, kind: metadata.contentKind),
            const SizedBox(height: AppTokens.space24),
          ],
          _TransferInfoSection(
            isFailed: isFailed,
            metadata: metadata,
            controller: controller,
            item: item,
            buildAutoResumeRow: _buildAutoResumeRow,
          ),
          const SizedBox(height: AppTokens.space32),
          _buildActions(controller, metadata),
        ],
      ),
    );
  }

  /// "Video (MP4)": the category, then the extension, as in the designs.
  static String _typeLabel(String fileName) {
    final ext = fileName.contains('.') ? fileName.split('.').last : '';
    final kind = switch (historyFileCategory(ext.toLowerCase())) {
      HistoryFileKind.image => 'uiFileKindImage',
      HistoryFileKind.video => 'uiFileKindVideo',
      HistoryFileKind.audio => 'ui88971439',
      HistoryFileKind.document => 'uiFileKindDocument',
      HistoryFileKind.archive => 'uiFileKindArchive',
      HistoryFileKind.other => 'uiFileKindFile',
    };
    final label = AppCopy.text(kind);
    return ext.isEmpty ? label : '$label (${ext.toUpperCase()})';
  }

  /// "Today, 10:42" / "Yesterday, 09:05" / "Mar 3, 14:11".
  static String _whenLabel(DateTime timestamp) {
    final at = timestamp.toLocal();
    final now = DateTime.now();
    final day = DateTime(at.year, at.month, at.day);
    final today = DateTime(now.year, now.month, now.day);
    final time = LocaleFormat.time(at);
    final diff = today.difference(day).inDays;
    if (diff == 0) return '${AppCopy.text('uie7c0775e')}, $time';
    if (diff == 1) return '${AppCopy.text('ui93ae68c7')}, $time';
    return '${LocaleFormat.monthDay(at)}, $time';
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
    final share = AppButton(
      onTap: () => _shareProof(metadata),
      icon: LucideIcons.share,
      label: AppCopy.text('ui210d68ec'),
      variant: AppButtonVariant.secondary,
    );
    final resend = AppButton(
      onTap: () async {
        await controller.resendEntry(item);
      },
      icon: LucideIcons.refresh_cw,
      label: AppCopy.text('ui2514b55c'),
      variant: AppButtonVariant.primary,
    );
    // Side by side, each label gets under half a phone's width and wraps
    // ("Share / receipt"), so phones stack them with the primary on top.
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 420) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            resend,
            const SizedBox(height: AppTokens.space12),
            share,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: share),
          const SizedBox(width: AppTokens.space12),
          Expanded(child: resend),
        ],
      );
    });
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
      AppToast.error(AppCopy.text('ui2094b3ad'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    }
  }
}

class _FileInfoSection extends StatelessWidget {
  const _FileInfoSection({
    required this.path,
    required this.exists,
    required this.item,
    required this.copy,
  });

  final String path;
  final bool exists;
  final TransferHistoryTableData item;
  final void Function(String) copy;

  @override
  Widget build(BuildContext context) {
    return FileDetailsSection(title: AppCopy.text('uic6ad2d39'), children: [
      FileDetailRow(
          label: AppCopy.text('uia6478e7c'),
          value: FileSizeFormatter.format(item.fileSize)),
      FileDetailRow(
          label: AppCopy.text('uid155d06d'),
          value: FileDetailsBody._typeLabel(item.fileName)),
      FileDetailRow(
        label: AppCopy.text('ui84aecf35'),
        value: exists ? AppCopy.text('ui789c166c') : AppCopy.text('ui21b18e23'),
        valueColor: exists
            ? AppTokens.successFor(context)
            : AppTokens.dangerFor(context),
      ),
      if (path.isNotEmpty)
        FileDetailRow(
            label: AppCopy.text('uifd6a4df1'),
            value: path,
            isMonospace: true,
            onCopy: () => copy(path)),
    ]);
  }
}

class _TransferInfoSection extends StatelessWidget {
  const _TransferInfoSection({
    required this.isFailed,
    required this.metadata,
    required this.controller,
    required this.item,
    required this.buildAutoResumeRow,
  });

  final bool isFailed;
  final TransferHistoryMetadata? metadata;
  final HistoryFeatureState controller;
  final TransferHistoryTableData item;
  final Widget Function(HistoryFeatureState, String) buildAutoResumeRow;

  @override
  Widget build(BuildContext context) {
    final metadata = this.metadata;
    return FileDetailsSection(title: AppCopy.text('ui8f1204'), children: [
      FileDetailRow(
          label: AppCopy.text('ui61fefc0a'),
          value: item.isSender
              ? AppCopy.text('ui1e9b3a8b')
              : AppCopy.text('uifb1b510')),
      FileDetailRow(
          label: AppCopy.text('ui3d8e8284'), value: item.userOrDeviceName),
      FileDetailRow(
          label: AppCopy.text('ui282db3b3'),
          value: FileDetailsBody._whenLabel(item.timestamp)),
      if (metadata != null) ...[
        FileDetailRow(
            label: AppCopy.text('ui6ed44af3'), value: metadata.routeLabel),
        FileDetailRow(
            label: AppCopy.text('uic2fe21db'),
            value: metadata.encrypted
                ? AppCopy.text('ui5a874e8')
                : AppCopy.text('uic01ba290')),
      ],
      if (isFailed) buildAutoResumeRow(controller, item.id),
    ]);
  }
}
