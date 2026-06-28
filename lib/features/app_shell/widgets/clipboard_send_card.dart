import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:path/path.dart' as p;
import 'package:file_picker/file_picker.dart' show PlatformFile;
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class ClipboardSendCard extends StatelessWidget {
  const ClipboardSendCard({
    super.key,
    required this.text,
    required this.onDismiss,
  });

  final String text;
  final VoidCallback onDismiss;

  bool get _isUrl => text.startsWith('http://') || text.startsWith('https://');

  Future<void> _handleSend(BuildContext context) async {
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'ClipboardSendCard._handleSend',
    );
    if (workflow == null) {
      AppToast.error('Could not find transfer workflow');
      return;
    }

    try {
      final tempDir = Directory.systemTemp;
      final fileName = _isUrl ? 'clipboard_link.txt' : 'clipboard_note.txt';
      final tempFile = File(p.join(tempDir.path, fileName));
      await tempFile.writeAsString(text);

      final platformFile = PlatformFile(
        name: p.basename(tempFile.path),
        size: await tempFile.length(),
        path: tempFile.path,
      );
      final shareableFile = ShareableFile.fromPlatformFile(platformFile);

      workflow.selectedFiles
        ..clear()
        ..add(shareableFile);

      await workflow.beginUnifiedSendFlow();
      onDismiss();
    } catch (e) {
      AppToast.error('Failed to prepare clipboard content', detail: e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryColor = theme.colorScheme.primary;

    return ZapCard(
      glow: primaryColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: isDark ? 0.15 : 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isUrl ? LucideIcons.link : LucideIcons.clipboard_paste,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: ZapTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isUrl ? 'Share Copied Link' : 'Share Copied Text',
                      style: ZapTokens.titleMd.copyWith(
                        color: ZapTokens.textFor(context),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: ZapTokens.space4),
                    Text(
                      text.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ZapTokens.bodyMd.copyWith(
                        color: ZapTokens.mutedTextFor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ZapTokens.space8),
              IconButton(
                icon: Icon(
                  LucideIcons.x,
                  color: ZapTokens.mutedTextFor(context),
                  size: 18,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: onDismiss,
                tooltip: 'Dismiss',
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space16),
          Row(
            children: [
              Expanded(
                child: ZapButton(
                  label: 'Send to Device',
                  icon: LucideIcons.send,
                  onTap: () => _handleSend(context),
                  size: ZapButtonSize.sm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
