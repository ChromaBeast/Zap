class TransferStringUtils {
  /// Converts an absolute path to a short user-friendly label.
  /// '/storage/emulated/0/Download/UniShare/f.jpg' -> 'Download/UniShare/f.jpg'
  static String friendlyPath(String path) {
    if (path == 'Browser Downloads') return path;
    const androidPrefix = '/storage/emulated/0/';
    if (path.startsWith(androidPrefix)) {
      return path.substring(androidPrefix.length);
    }
    // Desktop / iOS: show last 2 path segments (e.g. UniShare/file.jpg)
    final parts = path.replaceAll('\\', '/').split('/');
    if (parts.length >= 2) {
      return '${parts[parts.length - 2]}/${parts.last}';
    }
    return path;
  }

  /// Sanitizes a filename to prevent path traversal and remove illegal characters.
  static String sanitizeFilename(String name) {
    var sanitized = name.replaceAll('/', '_').replaceAll('\\', '_');
    sanitized = sanitized.replaceAll('..', '');
    sanitized = sanitized.replaceAll(RegExp(r'[^a-zA-Z0-9._\- ]'), '_');
    if (sanitized.trim().isEmpty) {
      sanitized = 'unnamed_file_${DateTime.now().millisecondsSinceEpoch}';
    }
    return sanitized;
  }

  /// Determines if a file transfer status indicates a terminal state.
  static bool isTerminalStatus(String status) {
    final lower = status.toLowerCase();
    return lower.startsWith('completed') ||
        lower.startsWith('cancelled') ||
        lower.startsWith('failed') ||
        lower.startsWith('rejected') ||
        lower.startsWith('no response') ||
        lower.startsWith('rate limited') ||
        lower.contains('timed out');
  }
}
