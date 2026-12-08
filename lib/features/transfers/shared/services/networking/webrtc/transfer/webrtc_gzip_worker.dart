import 'dart:async';
import 'dart:io' show ZLibEncoder;
import 'dart:isolate';
import 'dart:typed_data';

/// Input chunks handed to the worker but not yet compressed. Bounds memory to
/// a few read chunks and keeps the source paused while the worker catches up.
const int _maxChunksInFlight = 4;

/// Gzips [source] on a worker isolate, so the root isolate only copies bytes
/// across while the worker does the deflate work.
///
/// Output is the same byte stream `ZLibEncoder(gzip: true, level: level)`
/// produces in place. Backpressure is end to end: when the listener pauses, or
/// [_maxChunksInFlight] chunks are waiting on the worker, the source is paused.
/// Cancelling the result cancels the source and kills the worker.
Stream<List<int>> gzipOnWorker(Stream<List<int>> source, {int level = 1}) =>
    _GzipWorkerStream(source, level).stream;

/// State for one [gzipOnWorker] stream: the worker, its ports, and the
/// source subscription it throttles.
class _GzipWorkerStream {
  _GzipWorkerStream(this._source, this._level) {
    _out = StreamController<List<int>>(
      onListen: _spawnWorker,
      onPause: _syncSourcePause,
      onResume: _syncSourcePause,
      onCancel: () => _finish(),
    );
  }

  final Stream<List<int>> _source;
  final int _level;
  late final StreamController<List<int>> _out;
  StreamSubscription<List<int>>? _sub;
  ReceivePort? _port;
  Isolate? _worker;
  SendPort? _toWorker;
  var _inFlight = 0;
  var _sourcePaused = false;
  var _finished = false;

  Stream<List<int>> get stream => _out.stream;

  void _syncSourcePause() {
    final s = _sub;
    if (s == null || _finished) return;
    final shouldPause = _out.isPaused || _inFlight >= _maxChunksInFlight;
    if (shouldPause && !_sourcePaused) {
      s.pause();
      _sourcePaused = true;
    } else if (!shouldPause && _sourcePaused) {
      s.resume();
      _sourcePaused = false;
    }
  }

  void _finish([Object? error, StackTrace? stack]) {
    if (_finished) return;
    _finished = true;
    unawaited(_sub?.cancel());
    _worker?.kill(priority: Isolate.immediate);
    _port?.close();
    if (error != null) _out.addError(error, stack);
    unawaited(_out.close());
  }

  /// Forwards source chunks once the worker has sent its inbox port.
  void _startForwarding(SendPort toWorker) {
    _toWorker = toWorker;
    _sub = _source.listen(
      (chunk) {
        _inFlight++;
        final bytes = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
        _toWorker!.send(TransferableTypedData.fromList([bytes]));
        _syncSourcePause();
      },
      onError: (Object error, StackTrace stack) => _finish(error, stack),
      onDone: () => _toWorker!.send(null),
      cancelOnError: true,
    );
    _syncSourcePause();
  }

  void _onWorkerMessage(Object? message) {
    if (_finished) return;
    if (message is SendPort) {
      _startForwarding(message);
    } else if (message is TransferableTypedData) {
      _out.add(message.materialize().asUint8List());
    } else if (message == _ack) {
      _inFlight--;
      _syncSourcePause();
    } else if (message == _done) {
      _finish();
    } else if (message is List) {
      // Isolate.spawn's onError: [error, stack] as strings.
      _finish(StateError('gzip worker failed: ${message.first}'),
          StackTrace.fromString('${message.last}'));
    } else if (message == null) {
      // onExit without a done message.
      _finish(StateError('gzip worker exited before finishing.'));
    }
  }

  Future<void> _spawnWorker() async {
    final receive = _port = ReceivePort()..listen(_onWorkerMessage);
    try {
      _worker = await Isolate.spawn(
        _gzipWorkerMain,
        _GzipWorkerArgs(receive.sendPort, _level),
        onError: receive.sendPort,
        onExit: receive.sendPort,
        debugName: 'zap-gzip',
      );
      if (_finished) _worker?.kill(priority: Isolate.immediate);
    } catch (error, stack) {
      _finish(error, stack);
    }
  }
}

const String _ack = 'ack';
const String _done = 'done';

class _GzipWorkerArgs {
  const _GzipWorkerArgs(this.reply, this.level);
  final SendPort reply;
  final int level;
}

void _gzipWorkerMain(_GzipWorkerArgs args) {
  final reply = args.reply;
  final inbox = ReceivePort();
  final encoder = ZLibEncoder(gzip: true, level: args.level)
      .startChunkedConversion(_ReplySink(reply));
  inbox.listen((message) {
    if (message is TransferableTypedData) {
      // The encoder emits synchronously, so this chunk's output is already
      // queued ahead of its ack.
      encoder.add(message.materialize().asUint8List());
      reply.send(_ack);
    } else {
      encoder.close();
      reply.send(_done);
      inbox.close();
    }
  });
  reply.send(inbox.sendPort);
}

class _ReplySink implements Sink<List<int>> {
  _ReplySink(this._reply);
  final SendPort _reply;

  @override
  void add(List<int> data) {
    if (data.isEmpty) return;
    final bytes = data is Uint8List ? data : Uint8List.fromList(data);
    _reply.send(TransferableTypedData.fromList([bytes]));
  }

  @override
  void close() {}
}
