/// No-op implementation for non-web platforms.
class WebFileSaver {
  static void saveFile(List<int> bytes, String fileName) {
    // Do nothing on non-web platforms. 
    // webrtc_manager handles IO specific saving separately.
  }
}
