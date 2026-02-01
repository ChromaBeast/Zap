/// A utility to handle file downloads specifically for web.
abstract class WebFileSaver {
  static void saveFile(List<int> bytes, String fileName) {
    throw UnsupportedError('Operation only supported on web platforms.');
  }
}
