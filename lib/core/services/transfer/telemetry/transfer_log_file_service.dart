import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class TransferLogFileService extends GetxService {
  File? _logFile;
  Future<void> _pendingWrite = Future<void>.value();

  Future<TransferLogFileService> init() async {
    if (kIsWeb) return this;

    final appDir = await getApplicationDocumentsDirectory();
    final logDir = Directory(p.join(appDir.path, 'UniShare', 'logs'));
    if (!await logDir.exists()) {
      await logDir.create(recursive: true);
    }

    _logFile = File(p.join(logDir.path, 'log.txt'));
    if (!await _logFile!.exists()) {
      await _logFile!.create(recursive: true);
    }

    return this;
  }

  String? get logFilePath => _logFile?.path;

  Future<File?> getLogFile() async {
    if (kIsWeb) return null;
    if (_logFile == null) {
      await init();
    }
    return _logFile;
  }

  void appendLine(String line) {
    if (kIsWeb) return;

    _pendingWrite = _pendingWrite.then((_) async {
      final file = await getLogFile();
      if (file == null) return;
      await file.writeAsString('$line\n',
          mode: FileMode.append, flush: false);
    }).catchError((Object error, StackTrace stackTrace) {
      Get.log('TransferLogFileService: write failed: $error');
    });
  }

  Future<void> clearLogs() async {
    if (kIsWeb) return;

    _pendingWrite = _pendingWrite.then((_) async {
      final file = await getLogFile();
      if (file == null) return;
      await file.writeAsString('', mode: FileMode.write, flush: true);
    }).catchError((Object error, StackTrace stackTrace) {
      Get.log('TransferLogFileService: clear failed: $error');
    });

    await _pendingWrite;
  }
}
