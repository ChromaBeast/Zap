import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';

class AddFilesZone extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const AddFilesZone({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final hasFiles = controller.selectedFiles.isNotEmpty;

      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZapTokens.space16,
          vertical: ZapTokens.space8,
        ),
        child: ZapCard(
          onTap: () => controller.pickFiles(type: FileType.any),
          padding: EdgeInsets.zero,
          child: AnimatedContainer(
            duration: ZapMotion.normal,
            curve: ZapMotion.ease,
            height: hasFiles ? 80 : 160,
            width: double.infinity,
            padding: const EdgeInsets.all(ZapTokens.space16),
            decoration: BoxDecoration(
              color: ZapTokens.elevatedFor(context),
              borderRadius: BorderRadius.circular(ZapTokens.radiusMd),
            ),
            child: hasFiles
                ? Row(
                    children: [
                      const Icon(
                        LucideIcons.uploadCloud,
                        color: ZapTokens.signalPurple,
                        size: 24,
                      ),
                      const SizedBox(width: ZapTokens.space16),
                      Expanded(
                        child: Text(
                          'Add more files or folders',
                          style: ZapTokens.titleMd.copyWith(
                            color: ZapTokens.textFor(context),
                          ),
                        ),
                      ),
                      Icon(
                        LucideIcons.plus,
                        color: ZapTokens.mutedTextFor(context),
                        size: 20,
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        LucideIcons.uploadCloud,
                        color: ZapTokens.signalPurple,
                        size: 36,
                      ),
                      const SizedBox(height: ZapTokens.space8),
                      Text(
                        'Tap to add files',
                        style: ZapTokens.titleMd.copyWith(
                          color: ZapTokens.textFor(context),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      Text(
                        'Supports files, folders, and archives',
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    });
  }
}
