import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:zap/shared/state/zap.dart';

/// Marks a file received from another device as downloaded, so Gatekeeper
/// checks apps, disk images and scripts before macOS opens them. Zap is not
/// sandboxed, so macOS does not add this by itself. `LSFileQuarantineEnabled`
/// is not used because it would also quarantine Zap's own updates.
///
/// Call it on the finished temp file: the mark moves along with a rename, so
/// the file is never visible at its destination without it. A disk that cannot
/// store the mark (some network and USB drives) does not fail the transfer.
Future<void> quarantineReceivedFile(String path) async {
  if (kIsWeb || !Platform.isMacOS) return;
  try {
    final result = await Process.run('/usr/bin/xattr', [
      '-w',
      'com.apple.quarantine',
      macosQuarantineValue(DateTime.now()),
      path,
    ]);
    if (result.exitCode != 0) {
      Zap.log('Could not quarantine a received file: ${result.stderr}');
    }
  } on ProcessException catch (error) {
    Zap.log('Could not quarantine a received file: ${error.message}');
  }
}

/// `flags;hex seconds;agent;id`. 0x0081 marks a download that the user has not
/// approved yet.
String macosQuarantineValue(DateTime time) {
  final seconds = time.millisecondsSinceEpoch ~/ 1000;
  return '0081;${seconds.toRadixString(16)};Zap;';
}
