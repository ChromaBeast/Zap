import 'dart:io' show File, Platform, Process;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:zap/shared/state/zap.dart';

/// Tells the operating system that a file came from someone else.
///
/// Browsers and mail apps leave this mark so SmartScreen, Office Protected
/// View and Gatekeeper check a file before it runs. Files Zap saves need the
/// same mark. Linux and Android have no equivalent.
class ReceivedFileMarker {
  const ReceivedFileMarker._();

  /// `ZoneId=3` is the internet zone.
  static const windowsZoneContent = '[ZoneTransfer]\r\nZoneId=3\r\n';

  static String windowsZoneStreamPath(String path) => '$path:Zone.Identifier';

  /// `0081`: downloaded, not yet approved by the user.
  static String macQuarantineValue(DateTime now) =>
      '0081;${(now.millisecondsSinceEpoch ~/ 1000).toRadixString(16)};Zap;';

  /// Marks the saved file at [path]. Best effort: a file system without
  /// alternate streams or attributes (exFAT, network shares) must not fail a
  /// transfer that has already been saved.
  static Future<void> mark(String path) async {
    if (kIsWeb) return;
    try {
      if (Platform.isWindows) {
        await File(windowsZoneStreamPath(path))
            .writeAsString(windowsZoneContent, flush: true);
      } else if (Platform.isMacOS) {
        await Process.run('/usr/bin/xattr', [
          '-w',
          'com.apple.quarantine',
          macQuarantineValue(DateTime.now()),
          path,
        ]);
      }
    } on Exception catch (error) {
      // Not the exception itself: it carries the user's file path.
      Zap.log('Received file could not be marked (${error.runtimeType})');
    }
  }
}
