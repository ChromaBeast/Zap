part of 'lan_direct_transport_service.dart';

/// One `sendFilesToDevice` call: the files, the cards it has created, and
/// whether anything has started (which makes a failure terminal).
class _LanSendJob {
  _LanSendJob(this.device, this.files);

  final DeviceModel device;
  final List<ShareableFile> files;
  final transferIds = <String>{};
  final _stamp = DateTime.now().microsecondsSinceEpoch;
  bool started = false;

  /// Unique per attempt, so cards, notifications and cancel routing never
  /// collide with an earlier attempt at the same file.
  String transferIdFor(int index) {
    final id = idAt(index);
    transferIds.add(id);
    return id;
  }

  String idAt(int index) => 'lan_${_stamp}_$index';
}

extension LanDirectTransportServiceSend on LanDirectTransportService {
  Future<bool> sendFilesToDevice(
    DeviceModel device,
    List<ShareableFile> files, {
    LanDiscoveredEndpoint? endpoint,
    bool silentFailure = false,
    Duration connectTimeout = const Duration(seconds: 4),
    PreparedLanConnection? preparedConnection,
  }) async {
    if (preparedConnection != null &&
        preparedConnection.deviceId != device.id) {
      throw StateError('Prepared LAN connection targets another device.');
    }
    if (files.any((f) => f.path == null || f.path!.isEmpty)) {
      // Path-less files (content URIs, web bytes) cannot be streamed from disk.
      // Decline the whole batch before anything starts so another transport
      // can carry it instead of silently dropping files.
      await preparedConnection?.dispose();
      return false;
    }

    final first = preparedConnection ??
        await prepareDeviceConnection(
          device,
          endpoint: endpoint,
          connectTimeout: connectTimeout,
        );
    if (first == null) return false;

    return _sendWithRetry(
      _LanSendJob(device, files),
      first,
      endpoint: endpoint,
      connectTimeout: connectTimeout,
    );
  }

  /// One pass over [indices] on [first] plus any extra sockets. Failures are
  /// thrown as they are; `_sendWithRetry` decides whether to go again.
  Future<bool> _sendAttempt(
    _LanSendJob job,
    List<int> indices,
    PreparedLanConnection first, {
    required LanDiscoveredEndpoint? endpoint,
    required Duration connectTimeout,
  }) async {
    final files = job.files;
    // Large files spread across connections (on loopback, three 300 MB files
    // go ~2x faster on three sockets). Small files and bundles stay on the
    // first connection: in parallel they ran ~4x slower per file.
    final small = Queue<List<int>>();
    final large = Queue<List<int>>();
    for (final item
        in _planSendItems(files, indices, bundles: first.version >= 3)) {
      final isSmall = item.length > 1 ||
          files[item.single].size <=
              LanDirectTransportService._bundleFileMaxBytes;
      (isSmall ? small : large).add(item);
    }
    final lanes = (small.isEmpty ? 0 : 1) + large.length;
    final connections = [first];
    try {
      connections.addAll(await _openExtraConnections(
        job.device,
        endpoint: endpoint,
        connectTimeout: connectTimeout,
        count: (lanes < LanDirectTransportService._parallelConnections
                ? lanes
                : LanDirectTransportService._parallelConnections) -
            1,
      ));

      Object? failure;
      Future<void> worker(PreparedLanConnection connection) async {
        final takesSmall = identical(connection, first);
        while (failure == null) {
          final queue = takesSmall && small.isNotEmpty ? small : large;
          if (queue.isEmpty) break;
          final item = queue.removeFirst();
          try {
            if (item.length == 1) {
              await _sendSingle(connection, job, item.single);
            } else {
              await _sendBundle(connection, job, item);
            }
          } catch (error) {
            failure ??= error;
          }
        }
        if (failure == null) {
          await connection.guard(
              _writeFrame(connection.socket, {'type': 'batch_complete'}));
        }
      }

      await Future.wait(connections.map(worker));
      if (failure != null) throw failure!;
      return job.started;
    } finally {
      Object? disposeError;
      for (final connection in connections) {
        try {
          await connection.dispose();
        } catch (error) {
          disposeError ??= error;
        }
      }
      if (disposeError != null) throw disposeError;
    }
  }

  /// Groups runs of small files into bundles (v3 receivers only); every other
  /// file is its own item. Order is kept, so cards fill in roughly in order.
  List<List<int>> _planSendItems(List<ShareableFile> files, List<int> indices,
      {required bool bundles}) {
    final items = <List<int>>[];
    var bundle = <int>[];
    var bundleBytes = 0;
    void flush() {
      if (bundle.isNotEmpty) items.add(bundle);
      bundle = <int>[];
      bundleBytes = 0;
    }

    for (final i in indices) {
      final size = files[i].size;
      if (!bundles || size > LanDirectTransportService._bundleFileMaxBytes) {
        items.add([i]);
        continue;
      }
      if (bundle.length >= LanDirectTransportService._bundleMaxFiles ||
          bundleBytes + size > LanDirectTransportService._bundleMaxBytes) {
        flush();
      }
      bundle.add(i);
      bundleBytes += size;
    }
    flush();
    return items;
  }

  /// Extra sockets let several files move at once and hide the per-file round
  /// trips. Best effort: a refused, failed or queued connection is dropped and
  /// the batch carries on with what it has.
  Future<List<PreparedLanConnection>> _openExtraConnections(
    DeviceModel device, {
    required LanDiscoveredEndpoint? endpoint,
    required Duration connectTimeout,
    required int count,
  }) async {
    if (count <= 0) return const [];
    final opened = await Future.wait([
      for (var i = 0; i < count; i++)
        prepareDeviceConnection(device,
                endpoint: endpoint, connectTimeout: connectTimeout)
            .then<PreparedLanConnection?>((c) => c, onError: (_) => null),
    ]);
    final usable = <PreparedLanConnection>[];
    for (final connection in opened) {
      if (connection == null) continue;
      if (connection.queued) {
        // A queued socket would sit behind another sender's batch while our
        // offer times out. Leave the slot to them.
        await connection.dispose();
      } else {
        usable.add(connection);
      }
    }
    return usable;
  }
}
