import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;
  final IconData? icon;

  const ZapChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final bg = isSelected
        ? primaryColor.withValues(alpha: 0.16)
        : ZapTokens.elevatedFor(context);
    final fg = isSelected
        ? ZapTokens.textFor(context)
        : ZapTokens.mutedTextFor(context);

    return Semantics(
      button: onTap != null,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ZapTokens.rFull),
        child: AnimatedContainer(
          duration: ZapMotion.quick,
          curve: ZapMotion.spring,
          padding: const EdgeInsets.symmetric(
            horizontal: ZapTokens.space16,
            vertical: ZapTokens.space8,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(ZapTokens.rFull),
            boxShadow:
                isSelected ? ZapTokens.glow(primaryColor, 16) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: ZapTokens.space4),
              ],
              Text(
                label,
                style: ZapTokens.label.copyWith(
                  color: fg,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
