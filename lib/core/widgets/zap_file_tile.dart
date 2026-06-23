import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_file_thumb.dart';
import 'package:zap/core/widgets/zap_icon_button.dart';

/// Selected-file row.
///
/// Props: `name`, `sizeLabel`, optional `thumbnail`, `onRemove`, and `onTap`.
///
/// Example:
/// ```dart
/// ZapFileTile(name: file.name, sizeLabel: '24 MB', onRemove: remove)
/// ```
class ZapFileTile extends StatelessWidget {
  final String name;
  final String sizeLabel;
  final Widget? thumbnail;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  const ZapFileTile({
    super.key,
    required this.name,
    required this.sizeLabel,
    this.thumbnail,
    this.onRemove,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ZapTokens.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ZapTokens.space16,
          vertical: ZapTokens.space8,
        ),
        child: Row(
          children: [
            thumbnail ?? ZapFileThumb(fileName: name),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: ZapTokens.space4),
                  Text(
                    sizeLabel,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            if (onRemove != null)
              ZapIconButton(
                icon: LucideIcons.x,
                tooltip: 'Remove file',
                onTap: onRemove,
                size: 40,
              ),
          ],
        ),
      ),
    );
  }
}
