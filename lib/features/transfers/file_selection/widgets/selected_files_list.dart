import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_card.dart';

part 'selected_files_list_parts.dart';

class SelectedFilesList extends StatelessWidget {
  const SelectedFilesList({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppSignalBuilder(() {
        final files = controller.selectedFiles;
        if (files.isEmpty) {
          return const EmptyStateWidget(
            title: 'No files selected',
            message:
                'Add files or a folder to build a transfer, then choose a nearby device or friend.',
            icon: Icons.file_present_outlined,
          );
        }

        final dateAddedOrder = <String, int>{
          for (var i = 0; i < files.length; i++)
            shareableFileSelectionKey(files[i]): i,
        };
        final sortedFiles = sortSelectionFiles(
          files,
          mode: controller.selectionSortMode.value,
          dateAddedOrder: dateAddedOrder,
        );
        final groupedFiles = groupSelectionFiles(
          sortedFiles,
          mode: controller.selectionGroupMode.value,
        );

        final children = <Widget>[
          _SelectionControls(controller: controller),
        ];

        final showGroupHeader =
            controller.selectionGroupMode.value != SelectionGroupMode.none;
        for (final group in groupedFiles) {
          if (showGroupHeader) {
            children.add(
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: Text(
                  '${group.label} (${group.files.length})',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.78),
                      ),
                ),
              ),
            );
          }
          for (final file in group.files) {
            children.add(_FileRow(
              file: file,
              onPreview: () => _openPreview(context, file),
              onRemove: () => controller.removeSelectedFile(file),
            ));
          }
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          itemCount: children.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, index) => children[index],
        );
      }),
    );
  }

  Future<void> _openPreview(BuildContext context, ShareableFile file) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _FilePreviewDialog(file: file),
    );
  }
}
