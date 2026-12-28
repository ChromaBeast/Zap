import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

/// Largest frame the socket will accept. An encrypted chunk is at most the
/// send tuning's chunk size plus a 20-byte header, so anything near this is a
/// corrupt or hostile length prefix.
const int webRtcLanMaxFrameBytes = 4 * 1024 * 1024;

/// A TCP socket carrying length-prefixed frames: `[uint32 BE length][frame]`.
///
/// The frames are the same AES-GCM wire frames the data channel carries; this
/// class only delimits them. It never inspects their content.
class WebRTCLanFrameSocket {
  WebRTCLanFrameSocket(this._socket) {
    _socket.setOption(SocketOption.tcpNoDelay, true);
  }

  final Socket _socket;
  final _frames = StreamController<Uint8List>();
  final _done = Completer<Object?>();
  final BytesBuilder _pending = BytesBuilder(copy: false);
  StreamSubscription<Uint8List>? _subscription;
  bool _closed = false;

  /// Completes with null on a clean end of stream, or the error that ended it.
  Future<Object?> get done => _done.future;
  bool get isClosed => _closed;

  /// Parsed frames, in order. Starts after the first listener; bytes read
  /// before the handshake finishes must go through [readExact].
  Stream<Uint8List> get frames => _frames.stream;

  final List<int> _handshakeBytes = <int>[];
  Completer<void>? _handshakeWake;

  /// Begins reading. Bytes are held for [readExact] until [startFraming].
  void start() {
    _subscription = _socket.listen(
      _onData,
      onError: (Object error, StackTrace _) => _finish(error),
      onDone: () => _finish(null),
      cancelOnError: true,
    );
  }

  bool _framing = false;

  void _onData(Uint8List data) {
    if (!_framing) {
      _handshakeBytes.addAll(data);
      _handshakeWake?.complete();
      _handshakeWake = null;
      return;
    }
    _ingest(data);
  }

  /// Reads exactly [count] bytes of handshake before framing begins.
  Future<Uint8List> readExact(int count, {required Duration timeout}) async {
    final deadline = DateTime.now().add(timeout);
    while (_handshakeBytes.length < count) {
      if (_closed) throw const SocketException('LAN socket closed');
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) throw TimeoutException('LAN handshake');
      _handshakeWake = Completer<void>();
      await _handshakeWake!.future.timeout(remaining);
    }
    final out = Uint8List.fromList(_handshakeBytes.sublist(0, count));
    _handshakeBytes.removeRange(0, count);
    return out;
  }

  /// Switches from raw handshake reads to frame parsing. Anything the peer
  /// already sent past the handshake is parsed first.
  void startFraming() {
    _framing = true;
    if (_handshakeBytes.isNotEmpty) {
      final rest = Uint8List.fromList(_handshakeBytes);
      _handshakeBytes.clear();
      _ingest(rest);
    }
  }

  /// How many bytes must be buffered before the next frame is complete. Until
  /// then reads are only collected: joining them on every read would copy a
  /// large frame once per TCP segment.
  int _neededBytes = 4;

  void _ingest(Uint8List data) {
    _pending.add(data);
    if (_pending.length < _neededBytes) return;
    final buffered = _pending.takeBytes();
    _neededBytes = 4;
    var offset = 0;
    while (buffered.length - offset >= 4) {
      final length = ByteData.sublistView(buffered, offset, offset + 4)
          .getUint32(0, Endian.big);
      if (length > webRtcLanMaxFrameBytes) {
        _finish(const FormatException('LAN frame too large'));
        return;
      }
      if (buffered.length - offset - 4 < length) {
        _neededBytes = 4 + length;
        break;
      }
      // Copied: the cipher pool hands the frame to a worker isolate.
      _frames.add(buffered.sublist(offset + 4, offset + 4 + length));
      offset += 4 + length;
    }
    if (offset < buffered.length) {
      _pending.add(Uint8List.sublistView(buffered, offset));
    }
  }

  void writeRaw(List<int> bytes) => _socket.add(bytes);

  /// Writes one frame. Throws if the socket has failed.
  Future<void> sendFrame(Uint8List frame) {
    if (_closed) throw const SocketException('LAN socket closed');
    final header = Uint8List(4);
    ByteData.sublistView(header).setUint32(0, frame.length, Endian.big);
    _socket.add(header);
    _socket.add(frame);
    return _socket.flush();
  }

  void _finish(Object? error) {
    if (_closed) return;
    _closed = true;
    _handshakeWake?.complete();
    _handshakeWake = null;
    if (!_done.isCompleted) _done.complete(error);
    unawaited(_frames.close());
    _socket.destroy();
  }

  /// Tears the socket down. Safe to call repeatedly.
  void close() {
    _subscription?.cancel();
    _finish(null);
  }
}
