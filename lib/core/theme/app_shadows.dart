import 'package:flutter/material.dart';

class AppShadows {
  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x0A000000),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  static const BoxShadow cardShadowDark = BoxShadow(
    color: Color(0x22000000),
    blurRadius: 16,
    offset: Offset(0, 6),
  );

  static List<BoxShadow> getCardShadow(BuildContext context) {
    return [
      Theme.of(context).brightness == Brightness.dark
          ? cardShadowDark
          : cardShadow
    ];
  }
}
