import 'dart:io';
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
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/history/widgets/history_status_diagnostic_card.dart';

class FileDetailsScreen extends StatelessWidget {
  const FileDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final item = Zap.arguments as TransferHistoryTableData?;
    if (item == null) {
      return const Scaffold(body: Center(child: Text('No details available')));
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
        title: const Text('File & Transfer Details'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HistoryStatusDiagnosticCard(item: item, metadata: metadata),
            const SizedBox(height: 20),
            _buildSectionTitle(context, 'File information'),
            const SizedBox(height: 10),
            _buildCard(context, cardBg, [
              _buildDetailRow(context, 'Name', item.fileName, onCopy: () => _copy(item.fileName)),
              _buildDetailRow(context, 'Size', FileSizeFormatter.format(item.fileSize)),
              _buildDetailRow(context, 'Type', item.fileName.split('.').last.toUpperCase()),
              _buildDetailRow(
                context,
                'Status on disk',
                exists ? 'Available locally' : 'Not on device',
                valueColor: exists ? AppTokens.signalGreen : AppTokens.signalRose,
              ),
              if (path.isNotEmpty)
                _buildDetailRow(context, 'Storage path', path, isMonospace: true, onCopy: () => _copy(path)),
            ]),
            const SizedBox(height: 24),
            _buildSectionTitle(context, 'Transfer information'),
            const SizedBox(height: 10),
            _buildCard(context, cardBg, [
              _buildDetailRow(context, 'Direction', item.isSender ? 'Sent file' : 'Received file'),
              _buildDetailRow(context, 'Opponent', item.userOrDeviceName, onCopy: () => _copy(item.userOrDeviceName)),
              _buildDetailRow(context, 'Completed at', item.timestamp.toLocal().toString()),
              if (metadata != null) ...[
                _buildDetailRow(context, 'Transfer route', metadata.routeLabel),
                _buildDetailRow(context, 'Security', metadata.encrypted ? 'End-to-end encrypted' : 'Standard connection'),
              ],
              if (isFailed) _buildAutoResumeRow(context, controller, item.id),
            ]),
            const SizedBox(height: 32),
            _buildActions(context, controller, item, metadata),
          ],
        ),
      ),
    );
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    AppToast.success('Copied to clipboard');
  }

  Widget _buildAutoResumeRow(BuildContext context, HistoryFeatureState controller, String id) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AppSignalBuilder(() {
        final isEnabled = controller.isAutoResumeEnabled(id);
        return SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Auto-resume on reconnect',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: const Text(
            'Starts transfer automatically when peer is online',
            style: TextStyle(fontSize: 12),
          ),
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
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.05)),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        itemCount: children.length,
        separatorBuilder: (_, __) => Divider(color: Theme.of(context).dividerColor.withValues(alpha: 0.05), height: 1),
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

  Widget _buildActions(BuildContext context, HistoryFeatureState controller, TransferHistoryTableData item,
      TransferHistoryMetadata? metadata) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => _shareProof(item, metadata),
            icon: const Icon(Icons.ios_share_rounded, size: 20),
            label: const Text('Share receipt', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () async {
              await controller.resendEntry(item);
            },
            icon: const Icon(Icons.refresh_rounded, size: 20),
            label: const Text('Resend file', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Future<void> _shareProof(TransferHistoryTableData item, TransferHistoryMetadata? metadata) async {
    try {
      final payload = TransferProofExportV1(
        generatedAt: DateTime.now(),
        entries: [item],
        metadata: metadata,
      );
      await SharePlus.instance.share(
        ShareParams(
          text: 'Zap transfer proof\n${const JsonEncoder.withIndent('  ').convert(payload.toJson())}',
        ),
      );
      AppToast.success('Receipt exported successfully');
    } catch (e) {
      AppToast.error('Could not export proof', detail: e.toString());
    }
  }
}
