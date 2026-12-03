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
Stream<List<int>> gzipOnWorker(Stream<List<int>> source, {int level = 1}) {
  late final StreamController<List<int>> out;
  StreamSubscription<List<int>>? sub;
  ReceivePort? port;
  Isolate? worker;
  SendPort? toWorker;
  var inFlight = 0;
  var sourcePaused = false;
  var finished = false;

  void syncSourcePause() {
    final s = sub;
    if (s == null || finished) return;
    final shouldPause = out.isPaused || inFlight >= _maxChunksInFlight;
    if (shouldPause && !sourcePaused) {
      s.pause();
      sourcePaused = true;
    } else if (!shouldPause && sourcePaused) {
      s.resume();
      sourcePaused = false;
    }
  }

  void finish([Object? error, StackTrace? stack]) {
    if (finished) return;
    finished = true;
    unawaited(sub?.cancel());
    worker?.kill(priority: Isolate.immediate);
    port?.close();
    if (error != null) out.addError(error, stack);
    unawaited(out.close());
  }

  void onWorkerMessage(Object? message) {
    if (finished) return;
    if (message is SendPort) {
      toWorker = message;
      sub = source.listen(
        (chunk) {
          inFlight++;
          final bytes = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
          toWorker!.send(TransferableTypedData.fromList([bytes]));
          syncSourcePause();
        },
        onError: (Object error, StackTrace stack) => finish(error, stack),
        onDone: () => toWorker!.send(null),
        cancelOnError: true,
      );
      syncSourcePause();
    } else if (message is TransferableTypedData) {
      out.add(message.materialize().asUint8List());
    } else if (message == _ack) {
      inFlight--;
      syncSourcePause();
    } else if (message == _done) {
      finish();
    } else if (message is List) {
      // Isolate.spawn's onError: [error, stack] as strings.
      finish(StateError('gzip worker failed: ${message.first}'),
          StackTrace.fromString('${message.last}'));
    } else if (message == null) {
      // onExit without a done message.
      finish(StateError('gzip worker exited before finishing.'));
    }
  }

  out = StreamController<List<int>>(
    onListen: () async {
      final receive = port = ReceivePort()..listen(onWorkerMessage);
      try {
        worker = await Isolate.spawn(
          _gzipWorkerMain,
          _GzipWorkerArgs(receive.sendPort, level),
          onError: receive.sendPort,
          onExit: receive.sendPort,
          debugName: 'zap-gzip',
        );
        if (finished) worker?.kill(priority: Isolate.immediate);
      } catch (error, stack) {
        finish(error, stack);
      }
    },
    onPause: syncSourcePause,
    onResume: syncSourcePause,
    onCancel: () => finish(),
  );
  return out.stream;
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
