import 'dart:typed_data';

/// A running SHA-256 over the bytes of an incoming transfer, fed as they are
/// received so that verification does not need a second pass over the saved
/// file.
///
/// Declared separately from its isolate implementation so [WebRTCTransferSession]
/// can hold one without importing `dart:isolate`, which does not compile for web.
abstract class WebRTCIncrementalDigest {
  /// Appends [chunk] in file order. Ignored after [finish].
  void add(Uint8List chunk);

  /// Returns the hex digest of everything added, or null if the digest was
  /// disposed or the backing worker failed — callers must fall back to hashing
  /// the file on disk in that case.
  Future<String?> finish();

  /// Abandons the digest and releases the worker. Safe to call twice.
  void dispose();
}
