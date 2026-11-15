import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_stream_inflater.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_adaptive_send_window.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_compression_policy.dart';

const _mb = 1024 * 1024;

WebRTCAdaptiveSendWindow _window() => WebRTCAdaptiveSendWindow(
      floor: _mb,
      ceiling: 16 * _mb,
      initial: 4 * _mb,
    );

void main() {
  group('adaptive send window', () {
    test('grows toward the ceiling when the buffer drains fast', () {
      final window = _window();
      // 3 MB in 10 ms is 300 MB/s: a 250 ms queue wants far more than 16 MB.
      window.recordDrain(3 * _mb, const Duration(milliseconds: 10));
      expect(window.highWaterMark, 8 * _mb, reason: 'at most doubles');
      window.recordDrain(6 * _mb, const Duration(milliseconds: 20));
      expect(window.highWaterMark, 16 * _mb);
      window.recordDrain(12 * _mb, const Duration(milliseconds: 40));
      expect(window.highWaterMark, 16 * _mb, reason: 'clamped to ceiling');
      expect(window.lowWaterMark, 4 * _mb);
    });

    test('shrinks toward the floor on a slow relay', () {
      final window = _window();
      // 512 KB/s: a 250 ms queue is 128 KB, below the floor.
      for (var i = 0; i < 6; i++) {
        window.recordDrain(_mb ~/ 2, const Duration(seconds: 1));
      }
      expect(window.highWaterMark, _mb);
      expect(window.drainBytesPerSecond, closeTo(_mb / 2, 1));
    });

    test('a single halving per sample, and empty samples are ignored', () {
      final window = _window();
      window.recordDrain(1024, const Duration(seconds: 10));
      expect(window.highWaterMark, 2 * _mb);
      window.recordDrain(0, const Duration(seconds: 1));
      window.recordDrain(-5, const Duration(seconds: 1));
      expect(window.highWaterMark, 2 * _mb);
    });

    test('a sub-millisecond wait is not read as an infinite rate', () {
      final window = _window();
      window.recordDrain(1024, Duration.zero);
      // 1 KB over the 1 ms minimum is 1 MB/s, so the window shrinks.
      expect(window.highWaterMark, lessThan(4 * _mb));
    });

    test('initial value is clamped into the bounds', () {
      expect(
          WebRTCAdaptiveSendWindow(
                  floor: _mb, ceiling: 2 * _mb, initial: _mb * 9)
              .highWaterMark,
          2 * _mb);
    });
  });

  group('compression gate', () {
    bool gate(String name,
            {int size = 65 * 1024,
            WebRTCConnectionProfile profile = WebRTCConnectionProfile.balanced,
            WebRTCConnectionRoute route = WebRTCConnectionRoute.relayed,
            bool peer = true}) =>
        webRtcShouldCompress(
          fileName: name,
          size: size,
          profile: profile,
          route: route,
          peerSupportsGzipStream: peer,
        );

    test('compresses text, data, logs and source code above 64 KB', () {
      for (final name in [
        'notes.txt',
        'data.JSON',
        'table.csv',
        'server.log',
        'main.dart',
        'app.py',
        'lib.rs',
        'page.html',
        'config.yaml',
      ]) {
        expect(gate(name), isTrue, reason: name);
      }
    });

    test('never compresses media, archives or extensionless files', () {
      for (final name in ['photo.jpg', 'movie.mp4', 'a.zip', 'app.apk', 'x']) {
        expect(gate(name), isFalse, reason: name);
      }
    });

    test('skips small files, LAN links and peers without the feature', () {
      expect(gate('a.txt', size: webRtcCompressionMinBytes), isFalse);
      expect(gate('a.txt', profile: WebRTCConnectionProfile.lanOptimized),
          isFalse);
      expect(gate('a.txt', route: WebRTCConnectionRoute.localNetwork), isFalse);
      expect(gate('a.txt', peer: false), isFalse);
      expect(gate('a.txt', profile: WebRTCConnectionProfile.relayOptimized),
          isTrue);
    });
  });

  group('stream inflater', () {
    final original = Uint8List.fromList(List.generate(200000, (i) => i % 7));
    final compressed = Uint8List.fromList(gzip.encode(original));

    test('inflates frame by frame to the original bytes', () {
      final inflater = WebRTCStreamInflater();
      final out = <int>[];
      for (var i = 0; i < compressed.length; i += 1000) {
        final end = (i + 1000).clamp(0, compressed.length);
        for (final piece in inflater.add(
            Uint8List.sublistView(compressed, i, end),
            remainingBytes: original.length - out.length)) {
          out.addAll(piece);
        }
      }
      expect(inflater.close(remainingBytes: original.length - out.length),
          isEmpty);
      expect(out, original);
    });

    test('refuses output beyond the declared size', () {
      final inflater = WebRTCStreamInflater();
      expect(() => inflater.add(compressed, remainingBytes: 1000),
          throwsStateError);
    });

    test('a corrupt gzip CRC is refused as it arrives', () {
      final tampered = Uint8List.fromList(compressed);
      tampered[tampered.length - 6] ^= 0xff;
      final inflater = WebRTCStreamInflater();
      expect(() => inflater.add(tampered, remainingBytes: original.length),
          throwsFormatException);
    });
  });
}
