import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Portable browser download fallback. The budget leaves room for encrypted
/// frames, pending reads, the browser's Blob snapshot, and the Flutter UI.
class WebRTCBrowserReceiveBuffer {
  WebRTCBrowserReceiveBuffer({this.byteLimit = maxBytes})
      : assert(byteLimit >= 0 && byteLimit <= maxBytes);

  static const maxBytes = 128 * 1024 * 1024;
  final int byteLimit;
  final chunks = <Uint8List>[];
  int length = 0;

  void add(Uint8List chunk) {
    if (length + chunk.length > byteLimit) {
      throw StateError('Browser download exceeds the memory limit.');
    }
    chunks.add(chunk);
    length += chunk.length;
  }

  Future<bool> verify({required int size, String? expectedSha256}) async {
    if (length != size) return false;
    if (expectedSha256 == null || expectedSha256.isEmpty) return true;
    final digest = await sha256.bind(_readChunks()).first;
    return digest.toString().toLowerCase() == expectedSha256.toLowerCase();
  }

  Stream<List<int>> _readChunks() async* {
    var lastYield = DateTime.now();
    for (final chunk in chunks) {
      // Keep even a large received frame from monopolizing the UI thread.
      for (var start = 0; start < chunk.length; start += 64 * 1024) {
        final end = (start + 64 * 1024).clamp(0, chunk.length);
        yield Uint8List.sublistView(chunk, start, end);
        if (DateTime.now().difference(lastYield).inMilliseconds >= 16) {
          await Future<void>.delayed(Duration.zero);
          lastYield = DateTime.now();
        }
      }
    }
  }

  void clear() {
    chunks.clear();
    length = 0;
  }
}
