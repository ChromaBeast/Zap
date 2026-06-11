import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class BulkActionBar extends StatelessWidget {
  final int count;
  final bool visible;
  final VoidCallback onResend;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  const BulkActionBar({
    super.key,
    required this.count,
    required this.visible,
    required this.onResend,
    required this.onRemove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      offset: visible ? Offset.zero : const Offset(0, 1.5),
      duration: ZapMotion.normal,
      curve: ZapMotion.spring,
      child: Padding(
        padding: const EdgeInsets.all(ZapTokens.space16),
        child: ZapCard(
          elevated: true,
          borderRadius: ZapTokens.r20,
          child: Row(
            children: [
              Text(
                '$count selected',
                style: ZapTokens.titleMd.copyWith(
                  color: ZapTokens.textFor(context),
                ),
              ),
              const Spacer(),
              ZapIconButton(
                icon: LucideIcons.rotateCcw,
                onTap: onResend,
              ),
              const SizedBox(width: ZapTokens.space8),
              ZapIconButton(
                icon: LucideIcons.trash2,
                onTap: onRemove,
              ),
              const SizedBox(width: ZapTokens.space8),
              ZapIconButton(
                icon: LucideIcons.fileX2,
                onTap: onDelete,
                glow: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
