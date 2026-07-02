import 'dart:async';

import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';

/// Represents a file that has been prepared for transfer.
class PreparedTransferFile {
  const PreparedTransferFile({
    required this.file,
    required this.transferId,
    required this.sha256,
  });

  final ShareableFile file;
  final String transferId;
  final String? sha256;
}

/// Progress callback for pipeline preparation.
typedef PipelineProgressCallback = void Function(
  int completed,
  int total,
  String currentFileName,
);

/// Pipelines file preparation for batch transfers.
/// 
/// Instead of preparing files sequentially (checksum → transfer → next file),
/// this pipeline prepares the next file while the current one is transferring,
/// reducing overall transfer time for batch operations.
class TransferPipeline {
  TransferPipeline({
    this.maxConcurrentPreparation = 2,
  });

  final int maxConcurrentPreparation;

  /// Prepares files for transfer in parallel.
  /// 
  /// Returns a stream of prepared files as they become ready.
  /// This allows the caller to start transferring files while
  /// remaining files are still being prepared.
  Stream<PreparedTransferFile> prepareFiles(
    List<ShareableFile> files, {
    String Function(int index)? transferIdGenerator,
    PipelineProgressCallback? onProgress,
  }) async* {
    final total = files.length;
    var completed = 0;

    for (var index = 0; index < files.length; index++) {
      final file = files[index];
      final transferId = transferIdGenerator?.call(index) ??
          'transfer_${DateTime.now().microsecondsSinceEpoch}_$index';

      onProgress?.call(completed, total, file.name);

      // Calculate checksum (uses isolate for large files)
      final sha256 = await TransferChecksum.sha256ForShareableFile(file);

      completed += 1;
      onProgress?.call(completed, total, file.name);

      yield PreparedTransferFile(
        file: file,
        transferId: transferId,
        sha256: sha256,
      );
    }
  }

  /// Prepares files in parallel with a buffer.
  /// 
  /// This method prepares files ahead of time, allowing the consumer
  /// to pull prepared files as needed. Useful when transfer speed
  /// is faster than preparation speed.
  Stream<PreparedTransferFile> prepareWithBuffer(
    List<ShareableFile> files, {
    int bufferSize = 2,
    String Function(int index)? transferIdGenerator,
    PipelineProgressCallback? onProgress,
  }) {
    final controller = StreamController<PreparedTransferFile>();
    final total = files.length;
    var completed = 0;
    var activePreparations = 0;
    var nextIndex = 0;
    var cancelled = false;

    void prepareNext() {
      if (cancelled) return;
      if (nextIndex >= files.length) {
        if (activePreparations == 0) {
          controller.close();
        }
        return;
      }

      if (activePreparations >= bufferSize) return;

      final index = nextIndex++;
      final file = files[index];
      final transferId = transferIdGenerator?.call(index) ??
          'transfer_${DateTime.now().microsecondsSinceEpoch}_$index';

      activePreparations++;
      onProgress?.call(completed, total, file.name);

      TransferChecksum.sha256ForShareableFile(file).then((sha256) {
        if (cancelled) return;

        completed++;
        activePreparations--;
        onProgress?.call(completed, total, file.name);

        controller.add(PreparedTransferFile(
          file: file,
          transferId: transferId,
          sha256: sha256,
        ));

        // Refill the freed buffer slot.
        prepareNext();
      }).catchError((error) {
        // Decrement so the stream can eventually close; refill the freed slot
        // or close if this was the last outstanding preparation.
        activePreparations--;
        if (!cancelled) {
          controller.addError(error);
        }
        if (activePreparations == 0 && nextIndex >= files.length) {
          controller.close();
        } else {
          prepareNext();
        }
      });

      // H2 fix: do NOT call prepareNext() here recursively — the loop in
      // the kick-start block and the .then() completion callbacks are the
      // only places that schedule new preparations.
    }

    // Start initial preparations
    for (var i = 0; i < bufferSize && i < files.length; i++) {
      prepareNext();
    }

    controller.onCancel = () {
      cancelled = true;
    };

    return controller.stream;
  }
}

/// A synchronized queue for coordinating file preparation and transfer.
/// 
/// The producer (preparation) adds prepared files to the queue,
/// while the consumer (transfer) removes them. This decouples
/// preparation from transfer, allowing both to run concurrently.
class TransferFileQueue {
  TransferFileQueue();

  final _queue = <PreparedTransferFile>[];
  final _waiters = <Completer<PreparedTransferFile?>>[];
  bool _closed = false;

  /// Adds a prepared file to the queue.
  void add(PreparedTransferFile file) {
    if (_closed) return;
    
    if (_waiters.isNotEmpty) {
      final waiter = _waiters.removeAt(0);
      waiter.complete(file);
    } else {
      _queue.add(file);
    }
  }

  /// Gets the next prepared file from the queue.
  /// 
  /// If the queue is empty, waits for a file to be added.
  /// Returns null if the queue is closed and empty.
  Future<PreparedTransferFile?> get next async {
    if (_queue.isNotEmpty) {
      return _queue.removeAt(0);
    }
    
    if (_closed) {
      return null;
    }

    final waiter = Completer<PreparedTransferFile?>();
    _waiters.add(waiter);
    return waiter.future;
  }

  /// Closes the queue. All pending waiters will receive null.
  void close() {
    _closed = true;
    for (final waiter in _waiters) {
      waiter.complete(null);
    }
    _waiters.clear();
  }

  /// Gets the current queue length.
  int get length => _queue.length;

  /// Returns true if the queue is closed and empty.
  bool get isExhausted => _closed && _queue.isEmpty;
}
