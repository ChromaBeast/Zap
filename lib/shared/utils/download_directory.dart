import 'dart:io' show Directory, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:zap/shared/state/app_runtime.dart';
import 'package:path_provider/path_provider.dart';

Future<Directory> getZapDownloadDirectory() async {
  Directory? downloadDir;
  try {
    if (!kIsWeb && Platform.isAndroid) {
      downloadDir = Directory('/storage/emulated/0/Download/Zap');
    } else if (!kIsWeb && Platform.isIOS) {
      downloadDir = await getApplicationDocumentsDirectory();
    } else if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      downloadDir = await getDownloadsDirectory();
      downloadDir ??= await getApplicationDocumentsDirectory();
      downloadDir = Directory('${downloadDir.path}/Zap');
    }
  } catch (e) {
    AppResources.log('Error getting downloads directory: $e');
    downloadDir = await getApplicationDocumentsDirectory();
  }

  final fallbackDir = await getApplicationDocumentsDirectory();
  final finalDir = downloadDir ?? fallbackDir;
  if (!await finalDir.exists()) {
    await finalDir.create(recursive: true);
  }
  return finalDir;
}
