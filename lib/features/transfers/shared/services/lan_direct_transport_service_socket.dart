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
  final Completer<List<int>> completer;
}

class _SocketReader {
  _SocketReader(Socket socket) {
    _subscription = socket.listen((List<int> data) {
      _buffer.add(data);
      _checkBuffer();
    }, onDone: () {
      _closed = true;
      _checkBuffer();
    }, onError: (Object error, StackTrace _) {
      _error = error;
      _checkBuffer();
    });
  }

  late final StreamSubscription<List<int>> _subscription;
  final BytesBuilder _buffer = BytesBuilder(copy: false);
  final List<_PendingRead> _pendingReads = [];
  bool _closed = false;
  Object? _error;
  Uint8List _unreadBytes = Uint8List(0);
  int _readOffset = 0;

  int get _bufferedLength => (_unreadBytes.length - _readOffset) + _buffer.length;

  void _checkBuffer() {
    while (_pendingReads.isNotEmpty) {
      final read = _pendingReads.first;
      if (_error != null) {
        if (!read.completer.isCompleted) {
          read.completer.completeError(_error!);
        }
        _pendingReads.removeAt(0);
      } else if (_bufferedLength >= read.length) {
        final available = _unreadBytes.length - _readOffset;
        if (available < read.length) {
          final remaining = _unreadBytes.sublist(_readOffset);
          final newBytes = _buffer.takeBytes();
          final merged = Uint8List(remaining.length + newBytes.length);
          merged.setRange(0, remaining.length, remaining);
          merged.setRange(remaining.length, merged.length, newBytes);
          _unreadBytes = merged;
          _readOffset = 0;
        }
        final wanted = _unreadBytes.sublist(_readOffset, _readOffset + read.length);
        _readOffset += read.length;

        // Compact if offset is large to avoid unbounded growth
        if (_readOffset > 64 * 1024 && _readOffset > _unreadBytes.length ~/ 2) {
          _unreadBytes = _unreadBytes.sublist(_readOffset);
          _readOffset = 0;
        }

        if (!read.completer.isCompleted) {
          read.completer.complete(wanted);
        }
        _pendingReads.removeAt(0);
      } else if (_closed) {
        if (!read.completer.isCompleted) {
          read.completer.completeError(StateError('Socket closed.'));
        }
        _pendingReads.removeAt(0);
      } else {
        break;
      }
    }
  }

  Future<Map<String, dynamic>> readFrame({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final header = await readBytes(4, timeout: timeout);
    final length = ByteData.sublistView(Uint8List.fromList(header)).getUint32(0);
    final payload = await readBytes(length, timeout: timeout);
    final decoded = jsonDecode(utf8.decode(payload));
    return decoded is Map<String, dynamic>
        ? decoded
        : Map<String, dynamic>.from(decoded as Map);
  }

  Future<List<int>> readBytes(
    int length, {
    Duration timeout = const Duration(seconds: 8),
  }) {
    final completer = Completer<List<int>>();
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
    _closed = true;
    _error = StateError('Reader closed.');
    _checkBuffer();
  }
}

Future<void> _writeFrame(Socket socket, Map<String, dynamic> value) async {
  final payload = utf8.encode(jsonEncode(value));
  final header = ByteData(4)..setUint32(0, payload.length);
  socket.add(header.buffer.asUint8List());
  socket.add(payload);
  await socket.flush();
}
