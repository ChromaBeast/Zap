import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_file_grouping.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_file_tile.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_models.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// A collapsible folder group header with child file tiles.
class TransferAcceptFolderGroup extends StatefulWidget {
  const TransferAcceptFolderGroup({
    super.key,
    required this.group,
    required this.selectedFileIds,
    required this.onToggleFile,
    required this.onToggleGroup,
  });

  final AcceptDialogFileGroup group;
  final Set<String> selectedFileIds;
  final ValueChanged<TransferAcceptFileOption> onToggleFile;
  final ValueChanged<AcceptDialogFileGroup> onToggleGroup;

  @override
  State<TransferAcceptFolderGroup> createState() =>
      _TransferAcceptFolderGroupState();
}

class _TransferAcceptFolderGroupState extends State<TransferAcceptFolderGroup> {
  bool _expanded = true;

  int get _selectedCount =>
      countSelectedInGroup(widget.group, widget.selectedFileIds);
  bool get _allSelected => _selectedCount == widget.group.files.length;
  bool get _someSelected => _selectedCount > 0 && !_allSelected;

  @override
  Widget build(BuildContext context) {
    final subtitleColor = AppTokens.mutedTextFor(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FolderHeader(
          label: widget.group.label,
          fileCount: widget.group.files.length,
          totalSize: widget.group.totalSize,
          allSelected: _allSelected,
          someSelected: _someSelected,
          expanded: _expanded,
          subtitleColor: subtitleColor,
          onToggleSelect: () => widget.onToggleGroup(widget.group),
          onToggleExpand: () => setState(() => _expanded = !_expanded),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final file in widget.group.files)
                  TransferAcceptFileTile(
                    file: file,
                    selected: widget.selectedFileIds.contains(file.id),
                    onChanged: () => widget.onToggleFile(file),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FolderHeader extends StatelessWidget {
  const _FolderHeader({
    required this.label,
    required this.fileCount,
    required this.totalSize,
    required this.allSelected,
    required this.someSelected,
    required this.expanded,
    required this.subtitleColor,
    required this.onToggleSelect,
    required this.onToggleExpand,
  });

  final String label;
  final int fileCount;
  final int totalSize;
  final bool allSelected;
  final bool someSelected;
  final bool expanded;
  final Color subtitleColor;
  final VoidCallback onToggleSelect;
  final VoidCallback onToggleExpand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onToggleExpand,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Checkbox(
              value: allSelected ? true : (someSelected ? null : false),
              tristate: true,
              onChanged: (_) => onToggleSelect(),
            ),
            Icon(
              expanded ? LucideIcons.folder_open : LucideIcons.folder,
              size: 20,
              color: AppTokens.accentFor(context),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppCopy.text('uic75b62f6', [
                      (fileCount).toString(),
                      (FileSizeFormatter.format(totalSize)).toString()
                    ]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subtitleColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              expanded ? LucideIcons.chevron_up : LucideIcons.chevron_down,
              size: 18,
              color: subtitleColor,
            ),
          ],
        ),
      ),
    );
  }
}
