import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_tokens.dart';

class SelectedFilesList extends StatelessWidget {
  const SelectedFilesList({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppSignalBuilder(() {
        final files = controller.selectedFiles;
        if (files.isEmpty) {
          return const AppEmptyState(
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

        return ReorderableListView.builder(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space8,
          ),
          proxyDecorator: (child, index, animation) {
            return AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                return Material(
                  color: Colors.transparent,
                  child: Transform.scale(
                    scale: 1 + animation.value * 0.03,
                    child: child,
                  ),
                );
              },
            );
          },
          onReorderItem: (oldIndex, newIndex) {
            final reordered = sortedFiles.toList(growable: true);
            final moved = reordered.removeAt(oldIndex);
            reordered.insert(newIndex, moved);
            controller.reorderSelectedFiles(reordered);
          },
          itemCount: sortedFiles.length,
          itemBuilder: (context, index) {
            final file = sortedFiles[index];
            final sizeLabel = FileSizeFormatter.format(file.size);
            final key = ValueKey(shareableFileSelectionKey(file));

            return Padding(
              key: key,
              padding: const EdgeInsets.only(bottom: 8),
              child: Dismissible(
                key: ValueKey('dismiss-${shareableFileSelectionKey(file)}'),
                direction: DismissDirection.endToStart,
                onDismissed: (_) {
                  controller.removeSelectedFile(file);
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: AppTokens.space20),
                  decoration: BoxDecoration(
                    color: AppTokens.signalRose.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(AppTokens.r16),
                  ),
                  child: const Icon(
                    LucideIcons.trash_2,
                    color: AppTokens.signalRose,
                  ),
                ),
                child: AppFileCard(
                  name: file.name,
                  size: sizeLabel,
                  type: _fileTypeLabel(file.name),
                  date: 'Ready to send',
                  onTap: () => _showFilePreview(context, file, sizeLabel),
                  thumbnail: AppFileGlyph(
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

void _showFilePreview(
  BuildContext context,
  ShareableFile file,
  String sizeLabel,
) {
  Zap.bottomSheet(
    SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space20,
          AppTokens.space12,
          AppTokens.space20,
          AppTokens.space24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(AppTokens.rFull),
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space20),
            Row(
              children: [
                AppFileGlyph(
                  mimeType: file.name.contains('.')
                      ? 'image/${file.name.split('.').last}'
                      : null,
                  size: 56,
                  glow: true,
                ),
                const SizedBox(width: AppTokens.space16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.displayMd.copyWith(
                          color: AppTokens.textFor(context),
                        ),
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        '$sizeLabel - ${_fileTypeLabel(file.name)}',
                        style: AppTokens.bodyMd.copyWith(
                          color: AppTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space20),
            _PreviewRow(label: 'Name', value: file.name),
            _PreviewRow(label: 'Size', value: sizeLabel),
            _PreviewRow(label: 'Type', value: _fileTypeLabel(file.name)),
            _PreviewRow(label: 'Path', value: file.path ?? file.displayPath),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: 'Done',
              fullWidth: true,
              onTap: Zap.back,
            ),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTokens.label.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space4),
          SelectableText(
            value,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
        ],
      ),
    );
  }
}

String _fileTypeLabel(String name) {
  final parts = name.split('.');
  if (parts.length < 2) return 'FILE';
  final ext = parts.last.trim();
  return ext.isEmpty ? 'FILE' : ext.toUpperCase();
}
