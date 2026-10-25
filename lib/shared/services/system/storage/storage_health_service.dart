import 'dart:convert';
import 'dart:io' show Directory, File, Platform, Process;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';

class StorageHealthResult {
  const StorageHealthResult({
    required this.writable,
    required this.enoughSpace,
    this.availableBytes,
    this.requiredBytesWithHeadroom,
    this.headroomRatio,
    this.errorMessage,
  });

  final bool writable;
  final bool enoughSpace;
  final int? availableBytes;
  final int? requiredBytesWithHeadroom;
  final double? headroomRatio;
  final String? errorMessage;
}

class StorageHealthService extends AppResource {
  static const _channel = MethodChannel('zap/storage');

  Future<StorageHealthResult> checkIncomingCapacity({
    required String directoryPath,
    required int bytesNeeded,
  }) async {
    // Browsers own download destinations and expose no filesystem probe or
    // disk-space guarantee. WebRTC separately enforces its receive memory cap.
    if (kIsWeb) {
      return const StorageHealthResult(writable: true, enoughSpace: true);
    }
    try {
      final writable = await _ensureDirectoryWritable(directoryPath);
      if (!writable) {
        return const StorageHealthResult(
          writable: false,
          enoughSpace: false,
          errorMessage: 'The selected folder is not writable.',
        );
      }

      final availableBytes = await _availableBytes(directoryPath);
      if (availableBytes == null) {
        return const StorageHealthResult(
          writable: true,
          enoughSpace: true,
        );
      }

      final requiredWithHeadroom = (bytesNeeded * 1.1).ceil();
      final headroomRatio =
          bytesNeeded <= 0 ? double.infinity : availableBytes / bytesNeeded;
      final enoughSpace = availableBytes >= requiredWithHeadroom;
      return StorageHealthResult(
        writable: true,
        enoughSpace: enoughSpace,
        availableBytes: availableBytes,
        requiredBytesWithHeadroom: requiredWithHeadroom,
        headroomRatio: headroomRatio,
        errorMessage: enoughSpace
            ? null
            : 'Not enough free space in the selected folder.',
      );
    } catch (e) {
      return StorageHealthResult(
        writable: false,
        enoughSpace: false,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> _ensureDirectoryWritable(String directoryPath) async {
    final directory = Directory(directoryPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final probe = File('${directory.path}${Platform.pathSeparator}.zap_probe');
    try {
      await probe.writeAsString('ok', flush: true);
      if (await probe.exists()) {
        await probe.delete();
      }
      return true;
    } catch (_) {
      final fallbackProbe =
          File('${directory.path}${Platform.pathSeparator}zap_probe.tmp');
      await fallbackProbe.writeAsString('ok', flush: true);
      if (await fallbackProbe.exists()) {
        await fallbackProbe.delete();
      }
      return true;
    }
  }

  Future<int?> _availableBytes(String directoryPath) async {
    if (kIsWeb) return null;
    if (Platform.isAndroid || Platform.isIOS) {
      final result = await _channel.invokeMethod<num>(
        'availableBytes',
        {'path': directoryPath},
      );
      return result?.toInt();
    }
    if (Platform.isWindows) {
      return _availableBytesWindows(directoryPath);
    }
    if (Platform.isLinux || Platform.isMacOS) {
      return _availableBytesPosix(directoryPath);
    }
    return null;
  }

  Future<int?> _availableBytesWindows(String directoryPath) async {
    final drive = directoryPath.length >= 2
        ? directoryPath.substring(0, 2).replaceAll("'", "''")
        : directoryPath.replaceAll("'", "''");
    final result = await Process.run(
      'powershell',
      [
        '-NoProfile',
        '-Command',
        "(Get-CimInstance Win32_LogicalDisk -Filter \"DeviceID='$drive'\").FreeSpace",
      ],
    );
    if (result.exitCode != 0) {
      return null;
    }
    final output = result.stdout.toString().trim();
    return int.tryParse(output);
  }

  Future<int?> _availableBytesPosix(String directoryPath) async {
    final result = await Process.run('df', ['-Pk', directoryPath]);
    if (result.exitCode != 0) {
      return null;
    }
    final lines = const LineSplitter().convert(result.stdout.toString().trim());
    if (lines.length < 2) {
      return null;
    }
    final parts = lines[1].trim().split(RegExp(r'\s+'));
    if (parts.length < 4) {
      return null;
    }
    final availableKb = int.tryParse(parts[3]);
    if (availableKb == null) {
      return null;
    }
    return availableKb * 1024;
  }
}
