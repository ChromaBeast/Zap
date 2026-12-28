import 'package:material_ui/material_ui.dart';

import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_file_glyph.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_models.dart';

/// Compact checklist row: checkbox, type glyph, name (+ path) and size.
class TransferAcceptFileTile extends StatelessWidget {
  const TransferAcceptFileTile({
    super.key,
    required this.file,
    required this.selected,
    required this.onChanged,
  });

  final TransferAcceptFileOption file;
  final bool selected;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    final hasPath = file.relativePath?.isNotEmpty == true;
    final size = FileSizeFormatter.format(file.size);
    // The path the file is saved under, not the one the sender announced.
    final savedPath = [
      ...TransferStringUtils.safeFolderSegments(file.relativePath),
      file.name,
    ].join('/');

    return InkWell(
      onTap: onChanged,
      borderRadius: BorderRadius.circular(AppTokens.r12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTokens.space2),
        child: Row(
          children: [
            Checkbox(value: selected, onChanged: (_) => onChanged()),
            AppFileGlyph(fileName: file.name, size: 22, glow: false),
            const SizedBox(width: AppTokens.space8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.bodyMd.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  if (hasPath)
                    Text(
                      '$savedPath | $size',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppTokens.bodyMd.copyWith(fontSize: 12, color: muted),
                    ),
                ],
              ),
            ),
            if (!hasPath) ...[
              const SizedBox(width: AppTokens.space8),
              Text(
                size,
                style: AppTokens.bodyMd.copyWith(
                  fontSize: 12,
                  fontFeatures: AppTokens.tabularNums,
                  color: muted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
