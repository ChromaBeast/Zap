import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Grouped detail card: section label above a neutral r20 card whose rows
/// are separated by hairlines.
class FileDetailsSection extends StatelessWidget {
  const FileDetailsSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final divider = AppTokens.subtleBorderFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HistorySectionLabel(
          title,
          padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space8),
        ),
        Container(
          decoration: historyCardDecoration(context),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(color: divider, height: 1, thickness: 1),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Label/value row: muted 14/400 label, 14/500 value right-aligned.
class FileDetailRow extends StatelessWidget {
  const FileDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.isMonospace = false,
    this.valueColor,
    this.onCopy,
  });

  final String label;
  final String value;
  final bool isMonospace;
  final Color? valueColor;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(width: AppTokens.space24),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: SelectableText(
                    value,
                    textAlign: TextAlign.end,
                    style: AppTokens.bodyMd.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      // 'monospace' is not a bundled family, so desktop
                      // renders missing glyphs; keep the bundled font there.
                      fontFamily:
                          isMonospace && !isDesktopTarget ? 'monospace' : null,
                      color: valueColor ?? AppTokens.textFor(context),
                    ),
                  ),
                ),
                if (onCopy != null) ...[
                  const SizedBox(width: AppTokens.space8),
                  InkWell(
                    borderRadius: BorderRadius.circular(AppTokens.r8),
                    onTap: onCopy,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Icon(
                        LucideIcons.copy,
                        size: 16,
                        color: AppTokens.accentFor(context),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
