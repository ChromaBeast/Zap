import 'package:flutter/foundation.dart';

/// True on Windows, macOS and Linux builds (the web build is not
/// considered desktop). Reads [defaultTargetPlatform] so widget tests, which
/// run as Android, keep the phone layout.
bool get isDesktopTarget {
  if (kIsWeb) return false;
  switch (defaultTargetPlatform) {
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
      return true;
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.fuchsia:
      return false;
  }
}

/// True when the platform's primary shortcut modifier is Command.
bool get usesCommandModifier => defaultTargetPlatform == TargetPlatform.macOS;
