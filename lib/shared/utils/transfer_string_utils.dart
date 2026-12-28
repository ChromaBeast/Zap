import 'package:path/path.dart' as p;
import 'package:zap/shared/models/transfer_ui_phase.dart';

class TransferStringUtils {
  /// Converts an absolute path to a short user-friendly label.
  /// '/storage/emulated/0/Download/Zap/f.jpg' -> 'Download/Zap/f.jpg'
  static String friendlyPath(String path) {
    if (path == 'Browser Downloads') return path;
    const androidPrefix = '/storage/emulated/0/';
    if (path.startsWith(androidPrefix)) {
      return path.substring(androidPrefix.length);
    }
    // Desktop / iOS: show last 2 path segments (e.g. Zap/file.jpg)
    final parts = path.replaceAll('\\', '/').split('/');
    if (parts.length >= 2) {
      return '${parts[parts.length - 2]}/${parts.last}';
    }
    return path;
  }

  // The last ranges are bidi controls and invisible characters, which can make
  // `invoice<U+202E>fdp.exe` read as a PDF. U+200C and U+200D stay: some
  // scripts and emoji need them.
  static final _unsafeFilenameChars =
      RegExp(r'[/\\<>:"|?*\x00-\x1F\x7F-\x9F\u061C\u200B\u200E\u200F'
          r'\u202A-\u202E\u2060-\u206F\uFEFF]');
  static final _trailingDotsAndSpaces = RegExp(r'[. ]+$');
  static final _windowsReservedName = RegExp(
      r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])(\..*)?$',
      caseSensitive: false);

  /// Sanitizes a filename to prevent path traversal and remove illegal characters.
  ///
  /// Only separators, characters Windows reserves, control characters and
  /// invisible or text-direction characters are replaced; letters in any
  /// script are kept, so `照片.jpg` survives intact.
  static String sanitizeFilename(String name) {
    var sanitized = name.replaceAll(_unsafeFilenameChars, '_');
    // Windows silently drops trailing dots and spaces, which would make
    // `a.` and `a` the same file. Stripping them also turns `.` and `..` empty.
    sanitized = sanitized.replaceAll(_trailingDotsAndSpaces, '');
    if (sanitized.trim().isEmpty) {
      // Always the same: the name is cleaned again at each step, and the one
      // that was approved must be the one that is saved.
      return 'unnamed_file';
    }
    if (_windowsReservedName.hasMatch(sanitized)) {
      sanitized = '_$sanitized';
    }
    return sanitized;
  }

  /// The safe folders of a sender-supplied relative path, without its last
  /// segment. Traversal segments are dropped before sanitizing, so `..` never
  /// becomes a junk folder, and both separators are honoured so a path built
  /// on Windows keeps its folders.
  static List<String> safeFolderSegments(String? relativePath) {
    final parts = (relativePath ?? '').split(RegExp(r'[/\\]'));
    return parts
        .take(parts.length - 1)
        .where((part) => part.trim().isNotEmpty && part != '.' && part != '..')
        .map(sanitizeFilename)
        .toList(growable: false);
  }

  /// Whether two sender-supplied relative paths lead to the same folder.
  static bool sameFolder(String? a, String? b) =>
      safeFolderSegments(a).join('/') == safeFolderSegments(b).join('/');

  /// Where a received file is saved under the receive directory: the folders
  /// of [relativePath], and always [fileName] itself.
  ///
  /// [fileName] is the name the user was shown and the risky-file guard
  /// checked. The last segment of [relativePath] comes from the sender
  /// separately and may differ, so it is never used.
  static String sanitizeRelativePath(
    String? relativePath, {
    required String fileName,
  }) =>
      p.joinAll([
        ...safeFolderSegments(relativePath),
        sanitizeFilename(fileName),
      ]);

  /// Determines if a file transfer status indicates a terminal state.
  ///
  /// Delegates to [inferTransferUiPhase] so that guards and row phases can no
  /// longer disagree about whether a status has ended.
  static bool isTerminalStatus(String status) =>
      inferTransferUiPhase(status).isTerminal;
}
