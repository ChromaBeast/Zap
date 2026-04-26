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

class _SocketReader {
  _SocketReader(Socket socket) {
    socket.listen((List<int> data) {
      _buffer.add(data);
      _waiter?.complete();
      _waiter = null;
    }, onDone: () {
      _closed = true;
      _waiter?.complete();
      _waiter = null;
    }, onError: (Object error, StackTrace _) {
      _error = error;
      _waiter?.complete();
      _waiter = null;
    });
  }

  final BytesBuilder _buffer = BytesBuilder(copy: false);
  Completer<void>? _waiter;
  bool _closed = false;
  Object? _error;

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
  }) async {
    while (_buffer.length < length) {
      if (_error != null) throw _error!;
      if (_closed) throw StateError('Socket closed.');
      _waiter ??= Completer<void>();
      await _waiter!.future.timeout(timeout);
    }
    final bytes = _buffer.takeBytes();
    final wanted = bytes.sublist(0, length);
    final rest = bytes.sublist(length);
    if (rest.isNotEmpty) _buffer.add(rest);
    return wanted;
  }
}

Future<void> _writeFrame(Socket socket, Map<String, dynamic> value) async {
  final payload = utf8.encode(jsonEncode(value));
  final header = ByteData(4)..setUint32(0, payload.length);
  socket.add(header.buffer.asUint8List());
  socket.add(payload);
  await socket.flush();
}
