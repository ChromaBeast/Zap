import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_file_thumb.dart';
import 'package:zap/core/widgets/app_icon_button.dart';

/// Selected-file row.
///
/// Props: `name`, `sizeLabel`, optional `thumbnail`, `onRemove`, and `onTap`.
///
/// Example:
/// ```dart
/// AppFileTile(name: file.name, sizeLabel: '24 MB', onRemove: remove)
/// ```
class AppFileTile extends StatelessWidget {
  final String name;
  final String sizeLabel;
  final Widget? thumbnail;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;

  const AppFileTile({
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
      borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space8,
        ),
        child: Row(
          children: [
            thumbnail ?? AppFileThumb(fileName: name),
            const SizedBox(width: AppTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    sizeLabel,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            if (onRemove != null)
              AppIconButton(
                icon: LucideIcons.x,
                tooltip: AppCopy.text('uiabcd3a39'),
                onTap: onRemove,
                size: 40,
              ),
          ],
        ),
      ),
    );
  }
}
