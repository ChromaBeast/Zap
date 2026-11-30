/// SHA-256 that uses the Rust library where it is bundled and allowed, and
/// `package:crypto` otherwise. Both produce the same digest.
///
/// - [startSha256Conversion] is a drop-in for
///   `sha256.startChunkedConversion(sink)`.
/// - [NativeSha256] is a running native digest for callers that want to skip
///   their worker isolate when native hashing is available.
///
/// Web always gets the `package:crypto` path and never imports `dart:ffi`.
library;

export 'native_sha256_io.dart'
    if (dart.library.js_interop) 'native_sha256_web.dart';
