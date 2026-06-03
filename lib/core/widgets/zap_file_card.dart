import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapFileCard extends StatelessWidget {
  final String name;
  final String size;
  final Widget? thumbnail;
  final VoidCallback? onRemove;

  const ZapFileCard({
    super.key,
    required this.name,
    required this.size,
    this.thumbnail,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final textPrimary = ZapTokens.textFor(context);
    final textSecondary = ZapTokens.mutedTextFor(context);

    return Container(
      padding: const EdgeInsets.all(ZapTokens.space8),
      decoration: BoxDecoration(
        color: ZapTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(ZapTokens.radiusMd),
        border: Border.all(color: ZapTokens.borderFor(context)),
      ),
      child: Row(
        children: [
          // File Icon or Thumbnail
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ZapTokens.cardFor(context),
              borderRadius: BorderRadius.circular(ZapTokens.radiusSm),
            ),
            child: thumbnail ??
                const Icon(
                  LucideIcons.file,
                  color: ZapTokens.signalPurple,
                  size: 20,
                ),
          ),
          const SizedBox(width: ZapTokens.space8),
          // File Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ZapTokens.titleMd.copyWith(
                    fontSize: 13,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: ZapTokens.space2),
                Text(
                  size,
                  style: ZapTokens.label.copyWith(
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Remove Button
          if (onRemove != null) ...[
            const SizedBox(width: ZapTokens.space8),
            IconButton(
              icon: const Icon(LucideIcons.x, size: 16),
              onPressed: onRemove,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
              color: textSecondary,
            ),
          ],
        ],
      ),
    );
  }
}
