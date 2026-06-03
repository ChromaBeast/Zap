import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class SelectedFilesList extends StatelessWidget {
  const SelectedFilesList({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppSignalBuilder(() {
        final files = controller.selectedFiles;
        if (files.isEmpty) {
          return const ZapEmptyState(
            title: 'No Files Selected',
            subtitle: 'Add files or a folder to build a transfer batch.',
          );
        }

        final dateAddedOrder = {
          for (var i = 0; i < files.length; i++)
            shareableFileSelectionKey(files[i]): i,
        };
        final sortedFiles = sortSelectionFiles(
          files,
          mode: controller.selectionSortMode.value,
          dateAddedOrder: dateAddedOrder,
        );

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20, vertical: ZapTokens.space8),
          itemCount: sortedFiles.length,
          itemBuilder: (context, index) {
            final file = sortedFiles[index];
            final sizeLabel = FileSizeFormatter.format(file.size);

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Dismissible(
                key: ValueKey(file.path ?? file.name),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  controller.removeSelectedFile(file);
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: ZapTokens.space20),
                  decoration: BoxDecoration(
                    color: ZapTokens.signalRose.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(ZapTokens.r16),
                  ),
                  child: const Icon(
                    LucideIcons.trash2,
                    color: ZapTokens.signalRose,
                  ),
                ),
                child: ZapFileTile(
                  name: file.name,
                  sizeLabel: sizeLabel,
                  thumbnail: ZapFileGlyph(
                    mimeType: file.name.contains('.')
                        ? 'image/${file.name.split('.').last}'
                        : null,
                    size: 40,
                    glow: true,
                  ),
                  onRemove: () => controller.removeSelectedFile(file),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
