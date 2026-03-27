import 'dart:io';
import 'package:flutter/foundation.dart';

/// Platform detection utility for identifying the current platform
/// and determining device categories (mobile vs desktop).
class PlatformDetector {
  /// Returns the current target platform
  static TargetPlatform get currentPlatform => defaultTargetPlatform;

  /// Returns true if running on Android
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  /// Returns true if running on iOS
  static bool get isIOS => !kIsWeb && Platform.isIOS;

  /// Returns true if running on Windows
  static bool get isWindows => !kIsWeb && Platform.isWindows;

  /// Returns true if running on macOS
  static bool get isMacOS => !kIsWeb && Platform.isMacOS;

  /// Returns true if running on Linux
  static bool get isLinux => !kIsWeb && Platform.isLinux;

  /// Returns true if running on Web
  static bool get isWeb => kIsWeb;

  /// Returns true if running on a mobile platform (Android or iOS)
  static bool get isMobile => isAndroid || isIOS;

  /// Returns true if running on a desktop platform (Windows, macOS, or Linux)
  static bool get isDesktop => isWindows || isMacOS || isLinux;

  /// Returns a string representation of the current platform
  static String get platformName {
    if (isWeb) return 'web';
    if (isAndroid) return 'android';
    if (isIOS) return 'ios';
    if (isWindows) return 'windows';
    if (isMacOS) return 'macos';
    if (isLinux) return 'linux';
    return 'unknown';
  }
}
