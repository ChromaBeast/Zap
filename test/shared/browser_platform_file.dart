import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';

/// A memory/stream picker handle with no filesystem or XFile fallback.
final class BrowserPlatformFile extends PlatformFile {
  BrowserPlatformFile({required this.size, required this.openStream});
  final int? size;
  final Stream<Uint8List> Function() openStream;
  int reads = 0;
  int asyncLengthReads = 0;
  @override
  String get name => 'browser.bin';
  @override
  String? get path => throw UnsupportedError('Browser files have no path');
  @override
  Uri get uri => Uri.parse('blob:test');
  @override
  XFile get xFile => throw UnsupportedError('Stream-only file');
  @override
  int? lengthSync() => size;
  @override
  Future<int?> length() async {
    asyncLengthReads++;
    return size;
  }

  @override
  Future<Uint8List> readAsBytes() => throw StateError('Must stream');
  @override
  Stream<Uint8List> readAsByteStream() {
    reads++;
    return openStream();
  }
}
