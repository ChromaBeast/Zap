import 'dart:convert';
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

/// Inflates a streamed gzip payload one frame at a time, so the receiver writes
/// and hashes the original bytes as they arrive and resume offsets stay in
/// original-file coordinates.
///
/// The decoder emits synchronously, so every [add] returns exactly the bytes
/// that frame produced. [add] and [close] take the number of bytes the file may
/// still grow by and throw as soon as the output would exceed it: a frame of a
/// few hundred kilobytes can inflate to a hundred megabytes, and the check has
/// to fire before that is held in memory, not after.
class WebRTCStreamInflater {
  WebRTCStreamInflater() {
    _input = ZLibDecoder(gzip: true).startChunkedConversion(_sink);
  }

  late final _BoundedCollector _sink = _BoundedCollector();
  late final ByteConversionSink _input;
  bool _closed = false;

  List<Uint8List> add(Uint8List compressed, {required int remainingBytes}) {
    if (_closed) throw StateError('Inflater already closed.');
    _sink.begin(remainingBytes);
    _input.add(compressed);
    return _sink.take();
  }

  /// Ends the stream. zlib reports corrupt data (including a bad gzip CRC) as
  /// a FormatException from [add] or here; it does not reliably flag a stream
  /// cut off after its last data block, so completeness rests on the declared
  /// size and the SHA-256, not on this.
  List<Uint8List> close({required int remainingBytes}) {
    if (_closed) return const <Uint8List>[];
    _closed = true;
    _sink.begin(remainingBytes);
    _input.close();
    return _sink.take();
  }
}

class _BoundedCollector implements Sink<List<int>> {
  final _pieces = <Uint8List>[];
  int _budget = 0;

  void begin(int budget) => _budget = budget;

  List<Uint8List> take() {
    final pieces = List<Uint8List>.of(_pieces);
    _pieces.clear();
    return pieces;
  }

  @override
  void add(List<int> data) {
    if (data.isEmpty) return;
    _budget -= data.length;
    if (_budget < 0) {
      throw StateError('Decompressed payload exceeds the declared size.');
    }
    _pieces.add(data is Uint8List ? data : Uint8List.fromList(data));
  }

  @override
  void close() {}
}
