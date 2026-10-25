import 'dart:io' show Directory, File, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:zap/shared/state/zap.dart';
import 'package:path_provider/path_provider.dart';

Future<Directory> getZapDownloadDirectory() async {
  if (kIsWeb) {
    return getApplicationDocumentsDirectory();
  }

  Directory? downloadDir;
  try {
    if (Platform.isAndroid) {
      try {
        final publicDownload = Directory('/storage/emulated/0/Download/Zap');
        if (!await publicDownload.exists()) {
          await publicDownload.create(recursive: true);
        }
        final probe = File('${publicDownload.path}/zap_probe.tmp');
        await probe.writeAsString('ok', flush: true);
        await probe.delete();
        downloadDir = publicDownload;
      } catch (_) {
        // Scoped storage blocks raw access to public Download/ on modern Android.
      }

      if (downloadDir == null) {
        try {
          final extDownloads = await getDownloadsDirectory();
          if (extDownloads != null) {
            final zapExt = Directory('${extDownloads.path}/Zap');
            if (!await zapExt.exists()) {
              await zapExt.create(recursive: true);
            }
            downloadDir = zapExt;
          }
        } catch (_) {}
      }

      if (downloadDir == null) {
        try {
          final extDir = await getExternalStorageDirectory();
          if (extDir != null) {
            final zapExt = Directory('${extDir.path}/Zap');
            if (!await zapExt.exists()) {
              await zapExt.create(recursive: true);
            }
            downloadDir = zapExt;
          }
        } catch (_) {}
      }
    } else if (Platform.isIOS) {
      downloadDir = await getApplicationDocumentsDirectory();
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      downloadDir = await getDownloadsDirectory();
      downloadDir ??= await getApplicationDocumentsDirectory();
      downloadDir = Directory('${downloadDir.path}/Zap');
    }
  } catch (e) {
    Zap.log('Error getting downloads directory: $e');
  }

  final fallbackDir = await getApplicationDocumentsDirectory();
  var finalDir = downloadDir ?? Directory('${fallbackDir.path}/Zap');
  if (!await finalDir.exists()) {
    try {
      await finalDir.create(recursive: true);
    } catch (_) {
      finalDir = fallbackDir;
      if (!await finalDir.exists()) {
        await finalDir.create(recursive: true);
      }
    }
  }
  return finalDir;
}
