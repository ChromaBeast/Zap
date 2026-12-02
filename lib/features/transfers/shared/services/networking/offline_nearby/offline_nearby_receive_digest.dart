import 'dart:typed_data';

import 'package:zap/features/transfers/shared/services/transfer/receive/streaming_file_digest.dart';
import 'package:zap/shared/state/zap.dart';

/// The nearby receiver's streamed SHA-256 for one file, best-effort.
///
/// It is only an optimisation: any failure drops the digest and the receive
/// carries on, so finalization re-reads the temp file instead of the upload
/// failing over a hashing problem.
class OfflineNearbyReceiveDigest {
  /// [failForTesting] makes every [add] fail; set only by test hooks.
  OfflineNearbyReceiveDigest({bool failForTesting = false})
      : _digest = failForTesting
            ? _FailingStreamingFileDigest()
            : StreamingFileDigest();

  StreamingFileDigest? _digest;

  /// Hashes [chunk], which must not be modified afterwards.
  Future<void> add(List<int> chunk) async {
    final digest = _digest;
    if (digest == null) return;
    try {
      await digest.add(chunk is Uint8List ? chunk : Uint8List.fromList(chunk));
    } on Object catch (error) {
      Zap.log('OfflineNearby: streamed digest dropped (${error.runtimeType})');
      dispose();
    }
  }

  /// Null when the digest was dropped or its worker failed.
  Future<String?> finish() async {
    final digest = _digest;
    if (digest == null) return null;
    _digest = null;
    try {
      return await digest.finish();
    } on Object catch (error) {
      Zap.log('OfflineNearby: streamed digest failed (${error.runtimeType})');
      return null;
    } finally {
      digest.dispose();
    }
  }

  void dispose() {
    _digest?.dispose();
    _digest = null;
  }
}

class _FailingStreamingFileDigest extends StreamingFileDigest {
  @override
  Future<void> add(Uint8List chunk) async =>
      throw StateError('Injected digest failure.');
}
