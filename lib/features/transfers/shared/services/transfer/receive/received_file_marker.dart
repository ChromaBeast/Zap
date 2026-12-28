import 'dart:io' show File, Platform, Process, ProcessResult;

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

  /// Marks the saved file at [path]. False when the system supports a mark but
  /// it could not be written, as on exFAT or some network shares; that never
  /// fails a transfer that has already been saved.
  ///
  /// [operatingSystem] and [run] stand in for the platform in tests.
  static Future<bool> mark(
    String path, {
    String? operatingSystem,
    Future<ProcessResult> Function(String executable, List<String> arguments)
        run = Process.run,
  }) async {
    if (kIsWeb) return true;
    try {
      switch (operatingSystem ?? Platform.operatingSystem) {
        case 'windows':
          await File(windowsZoneStreamPath(path))
              .writeAsString(windowsZoneContent, flush: true);
        case 'macos':
          final result = await run('/usr/bin/xattr', [
            '-w',
            'com.apple.quarantine',
            macQuarantineValue(DateTime.now()),
            path,
          ]);
          if (result.exitCode != 0) {
            Zap.log('Received file not marked (xattr ${result.exitCode})');
            return false;
          }
      }
      return true;
    } on Exception catch (error) {
      // Not the exception itself: it carries the user's file path.
      Zap.log('Received file could not be marked (${error.runtimeType})');
      return false;
    }
  }
}
