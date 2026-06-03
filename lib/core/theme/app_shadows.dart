import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class AppShadows {
  static const BoxShadow premiumCardShadow = BoxShadow(
    color: Color(0x0F111827),
    blurRadius: 16,
    offset: Offset(0, 6),
  );

  static const BoxShadow premiumCardShadowDark = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 20,
    offset: Offset(0, 8),
  );

  static List<BoxShadow> getCardShadow(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? ZapTokens.shadowSm
        : [premiumCardShadow];
  }

  static List<BoxShadow> getGlowPrimary() => ZapTokens.glowPrimary;
}
