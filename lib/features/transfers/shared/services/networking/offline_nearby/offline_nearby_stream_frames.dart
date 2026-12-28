import 'dart:math' as math;
import 'dart:typed_data';

/// Wire framing for nearby protocol v3 streamed uploads.
///
/// The request body is the concatenation of one frame per chunk starting at
/// the resume chunk. A frame is `nonce(12) | cipherText | mac(16)`: the same
/// AES-GCM box (and AAD) the per-chunk v2 upload sends as JSON, only raw.
/// When the receiver verifies the digest at the end, a fixed-size trailer
/// follows the last frame: 64 hex digest chars + 44 base64url proof chars, or
/// (with `x-zap-digest: sealed`) one AES-GCM frame holding the digest.
abstract final class NearbyStreamFraming {
  static const nonceLength = 12;
  static const macLength = 16;
  static const digestTrailerLength = 64 + 44;

  /// Plaintext length that makes a sealed trailer exactly as long as the
  /// plain one, so a body has the same length either way.
  static const sealedDigestLength =
      digestTrailerLength - nonceLength - macLength;

  static int totalChunks(int fileSize, int chunkSize) =>
      math.max(1, (fileSize / chunkSize).ceil());

  static int plainSize(int fileSize, int chunkIndex, int chunkSize) =>
      (fileSize - chunkIndex * chunkSize).clamp(0, chunkSize);

  static int frameLength(int plainSize) => nonceLength + plainSize + macLength;

  /// Exact request body length for streaming from [startChunk].
  static int bodyLength({
    required int fileSize,
    required int chunkSize,
    required int startChunk,
    required bool digestTrailer,
  }) {
    // Computed, not looped: a peer declares the size.
    final frames = math.max(0, totalChunks(fileSize, chunkSize) - startChunk);
    final plainBytes = math.max(0, fileSize - startChunk * chunkSize);
    return frames * frameLength(0) +
        plainBytes +
        (digestTrailer ? digestTrailerLength : 0);
  }

  static Uint8List encodeFrame(
    List<int> nonce,
    List<int> cipherText,
    List<int> mac,
  ) {
    final frame = Uint8List(nonce.length + cipherText.length + mac.length);
    frame.setRange(0, nonce.length, nonce);
    frame.setRange(nonce.length, nonce.length + cipherText.length, cipherText);
    frame.setRange(nonce.length + cipherText.length, frame.length, mac);
    return frame;
  }

  static ({Uint8List nonce, Uint8List cipherText, Uint8List mac}) decodeFrame(
    Uint8List frame,
  ) {
    if (frame.length < nonceLength + macLength) {
      throw const FormatException('frame-too-short');
    }
    final macStart = frame.length - macLength;
    return (
      nonce: Uint8List.sublistView(frame, 0, nonceLength),
      cipherText: Uint8List.sublistView(frame, nonceLength, macStart),
      mac: Uint8List.sublistView(frame, macStart),
    );
  }
}

/// Splits [body] into [count] frames sized by [lengthOf] and awaits [onFrame]
/// for each. The subscription stays paused while [onFrame] runs, so at most
/// one frame plus one network read is buffered. Truncated or oversized bodies
/// throw a [FormatException].
Future<void> readNearbyFrames(
  Stream<List<int>> body, {
  required int count,
  required int Function(int index) lengthOf,
  required Future<void> Function(int index, Uint8List frame) onFrame,
}) async {
  var index = 0;
  var filled = 0;
  var buffer = count > 0 ? Uint8List(lengthOf(0)) : Uint8List(0);
  await for (final data in body) {
    var position = 0;
    while (position < data.length) {
      if (index >= count) throw const FormatException('trailing-bytes');
      final take = math.min(data.length - position, buffer.length - filled);
      buffer.setRange(filled, filled + take, data, position);
      filled += take;
      position += take;
      if (filled == buffer.length) {
        final frame = buffer;
        index += 1;
        await onFrame(index - 1, frame);
        if (index < count) {
          buffer = Uint8List(lengthOf(index));
          filled = 0;
        }
      }
    }
  }
  if (index != count) throw const FormatException('truncated-stream');
}
