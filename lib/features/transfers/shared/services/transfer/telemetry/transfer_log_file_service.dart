import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class TransferLogFileService extends GetxService {
  static const _defaultCurrentLogBytes = 256 * 1024;
  static const _defaultRotatedLogBytes = 256 * 1024;

  final int maxCurrentLogBytes;
  final int maxRotatedLogBytes;

  File? _logFile;
  File? _rotatedLogFile;
  Future<void> _pendingWrite = Future<void>.value();

  TransferLogFileService({
    this.maxCurrentLogBytes = _defaultCurrentLogBytes,
    this.maxRotatedLogBytes = _defaultRotatedLogBytes,
  })  : assert(maxCurrentLogBytes > 0),
        assert(maxRotatedLogBytes > 0);

  Future<TransferLogFileService> init() async {
    if (kIsWeb) return this;

    final appDir = await getApplicationDocumentsDirectory();
    final logDir = Directory(p.join(appDir.path, 'UniShare', 'logs'));
    if (!await logDir.exists()) {
      await logDir.create(recursive: true);
    }

    _logFile = File(p.join(logDir.path, 'log.txt'));
    _rotatedLogFile = File(p.join(logDir.path, 'log.1.txt'));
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

  Future<File?> getRotatedLogFile() async {
    if (kIsWeb) return null;
    if (_rotatedLogFile == null) {
      await init();
    }
    return _rotatedLogFile;
  }

  Future<List<File>> getLogFiles() async {
    if (kIsWeb) return const <File>[];

    final files = <File>[];
    final current = await getLogFile();
    if (current != null && await current.exists() && await current.length() > 0) {
      files.add(current);
    }

    final rotated = await getRotatedLogFile();
    if (rotated != null &&
        await rotated.exists() &&
        await rotated.length() > 0) {
      files.add(rotated);
    }

    return files;
  }

  void appendLine(String line) {
    if (kIsWeb) return;

    _pendingWrite = _pendingWrite.then((_) async {
      final file = await getLogFile();
      if (file == null) return;
      await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
      await _enforceRetention(file);
    }).catchError((Object error, StackTrace stackTrace) {
      Get.log('TransferLogFileService: write failed: $error');
    });
  }

  Future<void> clearLogs() async {
    if (kIsWeb) return;

    _pendingWrite = _pendingWrite.then((_) async {
      final current = await getLogFile();
      final rotated = await getRotatedLogFile();
      for (final file in <File?>[current, rotated]) {
        if (file == null) continue;
        await file.writeAsString('', mode: FileMode.write, flush: true);
      }
    }).catchError((Object error, StackTrace stackTrace) {
      Get.log('TransferLogFileService: clear failed: $error');
    });

    await _pendingWrite;
  }

  Future<void> flush() => _pendingWrite;

  Future<void> _enforceRetention(File file) async {
    final bytes = await file.readAsBytes();
    if (bytes.length <= maxCurrentLogBytes) return;

    final currentStart = bytes.length - maxCurrentLogBytes;
    final rotatedStart =
        (currentStart - maxRotatedLogBytes).clamp(0, bytes.length).toInt();
    final rotated = await getRotatedLogFile();
    if (rotated != null) {
      await rotated.writeAsBytes(
        bytes.sublist(rotatedStart, currentStart),
        flush: true,
      );
    }

    await file.writeAsBytes(
      bytes.sublist(currentStart),
      flush: true,
    );
  }
}
