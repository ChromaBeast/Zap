part of 'lan_direct_transport_service.dart';

class _ResolvedIncoming {
  const _ResolvedIncoming({
    required this.finalPath,
    required this.tempPath,
    this.skip = false,
  });

  final String finalPath;
  final String tempPath;
  final bool skip;
}

class _PendingRead {
  _PendingRead(this.length, this.completer);
  final int length;
  final Completer<Uint8List> completer;
}

class _SocketReader {
  static const _maxBufferedBytes = 8 * 1024 * 1024;
  static const _resumeBufferedBytes = 2 * 1024 * 1024;

  _SocketReader(Socket socket) {
    // Only senders watch it; the receiver must not surface it as uncaught.
    _peerGone.future.ignore();
    _subscription = socket.listen((List<int> data) {
      final bytes = data is Uint8List ? data : Uint8List.fromList(data);
      final opener = _opener;
      if (opener != null) {
        opener.add(bytes);
      } else {
        _addPlain(bytes);
      }
      _pauseIfBufferIsFull();
    }, onDone: () {
      // Records still being decrypted are delivered before the close.
      (_opener?.idle ?? Future<void>.value()).then((_) {
        _closed = true;
        _checkBuffer();
        _signalPeerGone(const SocketException('Connection closed by peer.'));
      });
    }, onError: (Object error, StackTrace _) {
      _error = error;
      _checkBuffer();
      _signalPeerGone(error);
    });
  }

  /// Fails when the peer ends or breaks the connection; never for [close].
  /// A sender watches it because a flush to a peer that closed cleanly can
  /// wait forever without `socket.done` reporting an error.
  Future<void> get peerGone => _peerGone.future;
  final _peerGone = Completer<void>();

  void _signalPeerGone(Object error) {
    if (!_peerGone.isCompleted) _peerGone.completeError(error);
  }

  late final StreamSubscription<List<int>> _subscription;
  LanRecordOpener? _opener;

  void _addPlain(Uint8List bytes) {
    _chunks.addLast(bytes);
    _chunksTotal += bytes.length;
    _checkBuffer();
  }

  /// From here on every byte read is an encrypted record. Bytes already
  /// buffered past the last frame read are records too, so they are fed in
  /// first.
  void enableDecryption(WebRTCChunkCipher cipher) {
    final leftover = <Uint8List>[];
    var first = true;
    for (final chunk in _chunks) {
      leftover.add(first && _frontOffset > 0
          ? Uint8List.sublistView(chunk, _frontOffset)
          : chunk);
      first = false;
    }
    _chunks.clear();
    _chunksTotal = 0;
    _frontOffset = 0;
    final opener = _opener = LanRecordOpener(
      cipher,
      onPlain: _addPlain,
      onError: (Object error) {
        _error ??= error;
        _checkBuffer();
        _signalPeerGone(error);
      },
    );
    for (final chunk in leftover) {
      opener.add(chunk);
    }
  }

  int get _bufferedBytes => _chunksTotal + (_opener?.pendingBytes ?? 0);
  final Queue<Uint8List> _chunks = Queue<Uint8List>();
  final List<_PendingRead> _pendingReads = [];
  bool _closed = false;
  Object? _error;
  int _chunksTotal = 0;
  int _frontOffset = 0;
  bool _subscriptionPaused = false;

  void _checkBuffer() {
    while (_pendingReads.isNotEmpty) {
      final read = _pendingReads.first;
      if (_error != null) {
        if (!read.completer.isCompleted) {
          read.completer.completeError(_error!);
        }
        _pendingReads.removeAt(0);
      } else if (_chunksTotal >= read.length) {
        final result = Uint8List(read.length);
        int bytesCopied = 0;
        while (bytesCopied < read.length) {
          final first = _chunks.first;
          final available = first.length - _frontOffset;
          final needed = read.length - bytesCopied;
          if (available <= needed) {
            result.setRange(
                bytesCopied, bytesCopied + available, first, _frontOffset);
            bytesCopied += available;
            _chunks.removeFirst();
            _frontOffset = 0;
          } else {
            result.setRange(
                bytesCopied, bytesCopied + needed, first, _frontOffset);
            bytesCopied += needed;
            _frontOffset += needed;
          }
        }
        _chunksTotal -= read.length;

        if (!read.completer.isCompleted) {
          read.completer.complete(result);
        }
        _pendingReads.removeAt(0);
      } else if (_closed) {
        if (!read.completer.isCompleted) {
          read.completer.completeError(const SocketException('Socket closed.'));
        }
        _pendingReads.removeAt(0);
      } else {
        break;
      }
    }
    _resumeIfBufferedDataDrained();
  }

  void _pauseIfBufferIsFull() {
    if (_subscriptionPaused || _closed || _bufferedBytes < _maxBufferedBytes) {
      return;
    }
    _subscriptionPaused = true;
    _subscription.pause();
  }

  void _resumeIfBufferedDataDrained() {
    if (!_subscriptionPaused ||
        _closed ||
        _bufferedBytes > _resumeBufferedBytes) {
      return;
    }
    _subscriptionPaused = false;
    _subscription.resume();
  }

  Future<LanSocketFrame> readFrame({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final header = await readBytes(4, timeout: timeout);
    final length = ByteData.sublistView(header).getUint32(0);
    if (length == 0 || length > 64 * 1024) {
      throw const FormatException('Invalid LAN frame length.');
    }
    final payload = await readBytes(length, timeout: timeout);
    final decoded = jsonDecode(utf8.decode(payload));
    final map = decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map);
    return LanSocketFrame.fromMap(map);
  }

  Future<Uint8List> readBytes(
    int length, {
    Duration timeout = const Duration(seconds: 8),
  }) {
    final completer = Completer<Uint8List>();
    final pending = _PendingRead(length, completer);
    _pendingReads.add(pending);

    _checkBuffer();

    if (completer.isCompleted) {
      return completer.future;
    }

    return completer.future.timeout(timeout, onTimeout: () {
      _pendingReads.remove(pending);
      throw TimeoutException('Socket read timeout.');
    });
  }

  void close() {
    _subscription.cancel();
    _opener?.dispose();
    _closed = true;
    _error = StateError('Reader closed.');
    _checkBuffer();
  }
}

/// Encrypts what is written to a socket once its handshake has finished.
final Expando<LanRecordSealer> _lanSealers = Expando<LanRecordSealer>();

/// Switches [socket] to encrypted records in both directions.
void _enableLanEncryption(
  Socket socket,
  _SocketReader reader, {
  required Uint8List sendKey,
  required Uint8List receiveKey,
}) {
  _lanSealers[socket] =
      LanRecordSealer(LanDirectAuth.newCipher(sendKey), socket.add);
  reader.enableDecryption(LanDirectAuth.newCipher(receiveKey));
}

void _disposeLanEncryption(Socket socket) {
  _lanSealers[socket]?.dispose();
  _lanSealers[socket] = null;
}

/// Writes [bytes] to [socket], encrypted once the handshake has finished.
void _socketAdd(Socket socket, Uint8List bytes) {
  final sealer = _lanSealers[socket];
  if (sealer == null) {
    socket.add(bytes);
  } else {
    sealer.add(bytes);
  }
}

/// Waits for queued records to be encrypted, then flushes [socket].
Future<void> _socketFlush(Socket socket) async {
  await _lanSealers[socket]?.drain();
  await socket.flush();
}

Future<void> _writeFrame(Socket socket, dynamic value) async {
  final map = value is LanSocketFrame
      ? value.toMap()
      : Map<String, dynamic>.from(value as Map);
  final payload = utf8.encode(jsonEncode(map));
  final framed = Uint8List(4 + payload.length);
  ByteData.sublistView(framed).setUint32(0, payload.length);
  framed.setRange(4, framed.length, payload);
  _socketAdd(socket, framed);
  await _socketFlush(socket);
}
