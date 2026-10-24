import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'dart:js_interop';

/// Web implementation of WebFileSaver using package:web and dart:js_interop.
class WebFileSaver {
  static void saveFile(List<int> bytes, String fileName) {
    saveChunks(
        [bytes is Uint8List ? bytes : Uint8List.fromList(bytes)], fileName);
  }

  static void saveChunks(Iterable<Uint8List> chunks, String fileName) {
    // Blob accepts typed chunks directly, avoiding a second contiguous Dart
    // allocation. The browser takes a snapshot before we release the chunks.
    final blob = web.Blob(chunks.map((chunk) => chunk.toJS).toList().toJS);

    // Create an object URL for the Blob
    final url = web.URL.createObjectURL(blob);

    // Create a hidden anchor element and trigger a download
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
    anchor.href = url;
    anchor.download = fileName;
    anchor.style.display = 'none';
    web.document.body!.appendChild(anchor);
    try {
      anchor.click();
    } finally {
      anchor.remove();
      // Keep the URL alive while the browser starts the download; release it
      // even if triggering the download throws.
      Future.delayed(const Duration(seconds: 30), () {
        web.URL.revokeObjectURL(url);
      });
    }
  }
}
