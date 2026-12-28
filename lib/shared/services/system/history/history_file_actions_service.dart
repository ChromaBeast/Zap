import 'dart:io' show Directory, File, Platform, Process;
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/received_file_marker.dart';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

class HistoryFileActionsService {
  static const _fileActionsChannel = MethodChannel('zap/file_actions');

  /// Types that only show or play something. Everything else (documents with
  /// macros, archives, web pages, anything runnable) waits for a tap.
  static const _autoOpenExtensions = <String>{
    // Images
    'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic', 'heif', 'avif', 'tif',
    'tiff',
    // Audio
    'mp3', 'm4a', 'aac', 'wav', 'ogg', 'oga', 'opus', 'flac', 'amr',
    // Video
    'mp4', 'm4v', 'mov', 'mkv', 'webm', 'avi', '3gp',
    // Text and PDF
    'txt', 'md', 'log', 'pdf',
  };

  /// Whether the file at [path] may open by itself after a receive. Judged by
  /// the name on disk, never by the name the sender announced.
  static bool canAutoOpen(String path) {
    final extension = p.extension(path).toLowerCase();
    return extension.isNotEmpty &&
        !AutoAcceptGuard.isRiskyFileName(p.basename(path)) &&
        _autoOpenExtensions.contains(extension.substring(1));
  }

  /// The step every transport runs on a file it has just saved: mark it as
  /// coming from someone else, then open it when [autoOpen] is on, its type is
  /// passive and the mark is in place.
  Future<void> handleReceived(String path, {required bool autoOpen}) async {
    final marked = await ReceivedFileMarker.mark(path);
    if (marked && autoOpen && canAutoOpen(path)) await openPath(path);
  }

  Future<bool> exists(String? path) async {
    if (kIsWeb || path == null || path.isEmpty) {
      return false;
    }
    return File(path).exists();
  }

  /// Opens [path] in the system's app for it.
  ///
  /// On desktop "opening" a program or script runs it, so those are shown in
  /// their folder instead. Android hands an APK to the system installer, which
  /// asks for itself.
  Future<bool> openPath(String path) async {
    if (Zap.maybeFind<TransferHistoryMetadataService>()
            ?.contentKindForPath(path)
        case ShareContentKind.text || ShareContentKind.link) {
      return false;
    }
    if (!await exists(path)) return false;
    if (kIsWeb) return false;
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        return await _fileActionsChannel.invokeMethod<bool>(
              'openFile',
              {'path': path},
            ) ??
            false;
      } on PlatformException {
        return false;
      } on MissingPluginException {
        return false;
      }
    }
    if (AutoAcceptGuard.isRiskyFileName(p.basename(path))) {
      return revealPath(path);
    }
    if (Platform.isWindows) {
      return _run('explorer.exe', [path]);
    }
    if (Platform.isMacOS) {
      return _run('open', [path]);
    }
    if (Platform.isLinux) {
      return _run('xdg-open', [path]);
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
