import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapColorSwatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  final String? label;

  const ZapColorSwatch({
    super.key,
    required this.color,
    this.selected = false,
    this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label ?? 'Color swatch',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.1 : 1,
          duration: ZapMotion.quick,
          curve: ZapMotion.spring,
          child: AnimatedContainer(
            duration: ZapMotion.quick,
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? Colors.white : Colors.transparent,
                width: 2,
              ),
              boxShadow: selected ? ZapTokens.glow(color, 18) : null,
            ),
          ),
        ),
      ),
    );
  }
}
