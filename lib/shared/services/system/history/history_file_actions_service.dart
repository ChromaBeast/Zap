import 'dart:io' show Directory, File, Platform, Process;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

class HistoryFileActionsService {
  Future<bool> exists(String? path) async {
    if (kIsWeb || path == null || path.isEmpty) {
      return false;
    }
    return File(path).exists();
  }

  Future<bool> openPath(String path) async {
    if (!await exists(path)) return false;
    if (kIsWeb) return false;
    if (Platform.isWindows) {
      return _run('explorer.exe', [path]);
    }
    if (Platform.isMacOS) {
      return _run('open', [path]);
    }
    if (Platform.isLinux) {
      return _run('xdg-open', [path]);
    }
    if (Platform.isAndroid || Platform.isIOS) {
      return sharePath(path);
    }
    return false;
  }

  Future<bool> revealPath(String path) async {
    if (!await exists(path)) return false;
    if (kIsWeb) return false;
    if (Platform.isWindows) {
      return _run('explorer.exe', ['/select,$path']);
    }
    if (Platform.isMacOS) {
      return _run('open', ['-R', path]);
    }
    if (Platform.isLinux) {
      return _run('xdg-open', [p.dirname(path)]);
    }
    if (Platform.isAndroid || Platform.isIOS) {
      return sharePath(path);
    }
    return false;
  }

  Future<bool> sharePath(String path) async {
    if (!await exists(path)) return false;
    await SharePlus.instance.share(
      ShareParams(files: <XFile>[XFile(path)]),
    );
    return true;
  }

  Future<bool> deletePath(String path) async {
    if (!await exists(path)) return false;
    await File(path).delete();
    final parent = Directory(p.dirname(path));
    if (await parent.exists() &&
        p.basename(parent.path) == '.zap-temp' &&
        (await parent.list().isEmpty)) {
      await parent.delete();
    }
    return true;
  }

  Future<bool> _run(String executable, List<String> args) async {
    final result = await Process.run(executable, args);
    return result.exitCode == 0;
  }
}
