import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class AppTextStyles {
  static TextStyle get displayLarge => GoogleFonts.inter(
        textStyle: ZapTokens.displayLg,
      );

  static TextStyle get titleLarge => GoogleFonts.inter(
        textStyle: ZapTokens.displayMd,
      );

  static TextStyle get titleMedium => GoogleFonts.inter(
        textStyle: ZapTokens.titleMd,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        textStyle: ZapTokens.bodyLg,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        textStyle: ZapTokens.bodyMd,
      );

  static TextStyle get labelLarge => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      );

  static TextStyle get labelSmall => GoogleFonts.inter(
        textStyle: ZapTokens.label,
      );
}
