import 'dart:typed_data';

/// No-op implementation for non-web platforms.
class WebFileSaver {
  static void saveChunks(Iterable<Uint8List> chunks, String fileName) {}

  static void saveFile(List<int> bytes, String fileName) {
    // Do nothing on non-web platforms.
    // webrtc_manager handles IO specific saving separately.
  }
}
