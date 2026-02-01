import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'dart:js_interop';

/// Web implementation of WebFileSaver using package:web and dart:js_interop.
class WebFileSaver {
  static void saveFile(List<int> bytes, String fileName) {
    // Create a Blob from the bytes
    final blob = web.Blob([Uint8List.fromList(bytes).toJS].toJS);
    
    // Create an object URL for the Blob
    final url = web.URL.createObjectURL(blob);
    
    // Create a hidden anchor element and trigger a download
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = fileName;
    anchor.click();
    
    // Clean up with a delay to ensure the browser has started the download
    Future.delayed(const Duration(milliseconds: 500), () {
      web.URL.revokeObjectURL(url);
    });
  }
}
