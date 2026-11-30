import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Web: always `package:crypto`.
ByteConversionSink startSha256Conversion(
  Sink<Digest> output, {
  bool? allowNative,
  String? libraryPath,
}) =>
    sha256.startChunkedConversion(output);

/// Web has no native library; [tryCreate] always returns null.
class NativeSha256 {
  static NativeSha256? tryCreate({String? libraryPath}) => null;

  void add(List<int> bytes) => throw UnsupportedError('No native SHA-256.');

  Digest close() => throw UnsupportedError('No native SHA-256.');

  void dispose() {}
}
