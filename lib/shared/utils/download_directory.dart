import 'dart:io' show Directory, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

Future<Directory> getUniShareDownloadDirectory() async {
  Directory? downloadDir;
  try {
    if (!kIsWeb && Platform.isAndroid) {
      downloadDir = Directory('/storage/emulated/0/Download/UniShare');
    } else if (!kIsWeb && Platform.isIOS) {
      downloadDir = await getApplicationDocumentsDirectory();
    } else if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      downloadDir = await getDownloadsDirectory();
      downloadDir ??= await getApplicationDocumentsDirectory();
      downloadDir = Directory('${downloadDir.path}/UniShare');
    }
  } catch (e) {
    Get.log('Error getting downloads directory: $e');
    downloadDir = await getApplicationDocumentsDirectory();
  }

  final fallbackDir = await getApplicationDocumentsDirectory();
  final finalDir = downloadDir ?? fallbackDir;
  if (!await finalDir.exists()) {
    await finalDir.create(recursive: true);
  }
  return finalDir;
}
