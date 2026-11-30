import 'dart:async';
import 'dart:io' show File;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:zap/shared/native/native_crypto_kill_switch.dart';
import 'package:zap/shared/native/native_sha256.dart';

/// Progress callback for checksum calculation
typedef ChecksumProgressCallback = void Function(double progress);

/// Default spacing between progress messages sent from a hashing isolate.
const int checksumIsolateProgressIntervalBytes = 8 * 1024 * 1024;

/// Forwards checksum progress so callers see strictly increasing values below
/// 1.0 and exactly one final 1.0, whichever hashing path produced them.
class ChecksumProgressReporter {
  ChecksumProgressReporter(this._onProgress);

  final ChecksumProgressCallback? _onProgress;
  double _last = 0;
  bool _completed = false;

  bool get isActive => _onProgress != null && !_completed;

  void reportBytes(int bytesRead, int totalBytes) {
    if (totalBytes > 0) report(bytesRead / totalBytes);
  }

  void report(double value) {
    final callback = _onProgress;
    if (callback == null || _completed || value.isNaN) return;
    final clamped = value.clamp(0.0, 1.0).toDouble();
    // The single 1.0 is reserved for [complete], after metadata checks pass.
    if (clamped >= 1.0 || clamped <= _last) return;
    _last = clamped;
    callback(clamped);
  }

  void complete() {
    if (_completed) return;
    _completed = true;
    _onProgress?.call(1.0);
  }
}

class ChecksumDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}

/// Hashes [path] in a background isolate. When [onBytesRead] is supplied, the
/// isolate reports the running byte count about every [progressIntervalBytes].
/// The isolate hashes with Rust when [allowNative] (default: the Remote Config
/// kill switch, read here because worker isolates have no Firebase) allows it
/// and the library loads there.
Future<String?> sha256FileInIsolate(
  String path, {
  void Function(int bytesRead)? onBytesRead,
  int progressIntervalBytes = checksumIsolateProgressIntervalBytes,
  bool? allowNative,
}) async {
  final useNative = allowNative ?? nativeCryptoAllowed();
  final port = onBytesRead == null ? null : ReceivePort();
  port?.listen((message) {
    if (message is int) onBytesRead!(message);
  });
  try {
    return await _runHashIsolate(
        path, port?.sendPort, progressIntervalBytes, useNative);
  } finally {
    port?.close();
  }
}

// Kept separate so the isolate closure captures only sendable values.
Future<String?> _runHashIsolate(
  String path,
  SendPort? progressPort,
  int progressIntervalBytes,
  bool useNative,
) {
  return Isolate.run(
    () => _hashFileSync(path, progressPort, progressIntervalBytes, useNative),
  );
}

String? _hashFileSync(
  String path,
  SendPort? progressPort,
  int progressIntervalBytes,
  bool useNative,
) {
  final file = File(path);
  if (!file.existsSync()) return null;

  final digestSink = ChecksumDigestSink();
  final inputSink = startSha256Conversion(digestSink, allowNative: useNative);
  final accessFile = file.openSync();
  final interval = progressIntervalBytes <= 0 ? 1 : progressIntervalBytes;
  var total = 0;
  var sinceReport = 0;

  try {
    final buffer = Uint8List(64 * 1024);
    while (true) {
      final bytesRead = accessFile.readIntoSync(buffer);
      if (bytesRead <= 0) break;
      if (bytesRead < buffer.length) {
        inputSink.add(Uint8List.sublistView(buffer, 0, bytesRead));
      } else {
        inputSink.add(buffer);
      }
      total += bytesRead;
      sinceReport += bytesRead;
      if (progressPort != null && sinceReport >= interval) {
        sinceReport = 0;
        progressPort.send(total);
      }
    }
  } finally {
    inputSink.close();
    accessFile.closeSync();
  }

  return digestSink.value?.toString();
}
