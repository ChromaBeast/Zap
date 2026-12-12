import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';

class SelectedFilesList extends StatelessWidget {
  const SelectedFilesList(
      {super.key, required this.controller, this.expand = true});

  final RemoteShareWorkflow controller;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final content = AppSignalBuilder(() {
      final files = controller.selectedFiles;
      if (files.isEmpty) {
        final empty = AppEmptyState(
          title: AppCopy.text('ui7c773c02'),
          subtitle: AppCopy.text('uib1bca6e'),
        );
        // Desktop: sit just under the drop zone instead of mid-page.
        if (!isDesktopTarget) return empty;
        return Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: AppTokens.space24),
            child: SingleChildScrollView(child: empty),
          ),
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
        primary: expand ? null : true,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space8,
          vertical: AppTokens.space4,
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
          final itemKey = ValueKey(shareableFileSelectionKey(file));

          return _SelectedFileRow(
            key: itemKey,
            file: file,
            sizeLabel: sizeLabel,
            controller: controller,
          );
        },
      );
    });
    return expand ? Expanded(child: content) : content;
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
            const BottomSheetDragHandle(),
            Row(
              children: [
                AppFileGlyph(
                  fileName: file.name,
                  size: 56,
                  tile: true,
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
            _PreviewRow(label: AppCopy.text('uife07306'), value: file.name),
            _PreviewRow(label: AppCopy.text('uia6478e7c'), value: sizeLabel),
            _PreviewRow(
                label: AppCopy.text('uid155d06d'),
                value: _fileTypeLabel(file.name)),
            _PreviewRow(
                label: AppCopy.text('uieb66e456'),
                value: file.path ?? file.displayPath),
            const SizedBox(height: AppTokens.space16),
            AppButton(
              label: AppCopy.text('ui8dd31791'),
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

class _SelectedFileRow extends StatelessWidget {
  const _SelectedFileRow({
    super.key,
    required this.file,
    required this.sizeLabel,
    required this.controller,
  });

  final ShareableFile file;
  final String sizeLabel;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space4),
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
            color: AppTokens.dangerFor(context).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppTokens.r16),
          ),
          child: Icon(
            LucideIcons.trash,
            color: AppTokens.dangerFor(context),
          ),
        ),
        child: AppFileCard(
          name: file.name,
          size: sizeLabel,
          type: _fileTypeLabel(file.name),
          onTap: () => _showFilePreview(context, file, sizeLabel),
          thumbnail: AppFileThumb.isThumbnailable(file.name)
              ? AppFileThumb(
                  fileName: file.name,
                  path: file.path,
                  size: 44,
                )
              : AppFileGlyph(fileName: file.name, size: 44, tile: true),
          onRemove: () => controller.removeSelectedFile(file),
        ),
      ),
    );
  }
}
