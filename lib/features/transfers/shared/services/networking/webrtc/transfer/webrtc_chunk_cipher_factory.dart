/// Picks the chunk cipher for a derived transfer key.
///
/// Native builds prefer the Rust cipher and fall back to the Dart isolate pool;
/// web builds never import `dart:ffi` and are not expected to call this.
library;

export 'webrtc_chunk_cipher_factory_io.dart'
    if (dart.library.js_interop) 'webrtc_chunk_cipher_factory_web.dart';
