/// Utility to format raw byte counts into human-readable strings.
class FileSizeFormatter {
  FileSizeFormatter._();

  static String format(int bytes) {
    if (bytes <= 0) return '0 B';
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    final formatted = size == size.truncateToDouble()
        ? size.toInt().toString()
        : size.toStringAsFixed(1);
    return '$formatted ${units[i]}';
  }
}
