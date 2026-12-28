import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as legacy_crypto;
import 'package:zap/shared/state/zap.dart';

import 'webrtc_lan_frame_socket.dart';

/// How long the sender gets to connect and complete the token exchange before
/// the transfer stays on the data channel.
const Duration webRtcLanConnectTimeout = Duration(milliseconds: 1500);

/// How long the receiver's one-shot listener stays open.
const Duration webRtcLanListenTimeout = Duration(seconds: 5);

/// Bad token presentations tolerated before the listener closes.
const int _maxBadAttempts = 3;

const int webRtcLanTokenBytes = 32;

Uint8List newWebRtcLanToken([Random? random]) {
  final rng = random ?? Random.secure();
  return Uint8List.fromList(
    List<int>.generate(webRtcLanTokenBytes, (_) => rng.nextInt(256)),
  );
}

/// HMAC keyed by the one-shot token, so the token itself never crosses the
/// unencrypted socket and each direction proves it holds it.
Uint8List webRtcLanProof(Uint8List token, String label, String transferId) {
  final mac = legacy_crypto.Hmac(legacy_crypto.sha256, token)
      .convert(utf8.encode('$label|$transferId'));
  return Uint8List.fromList(mac.bytes);
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

const String _helloLabel = 'zap-lan-hello';
const String _readyLabel = 'zap-lan-ready';

/// Only private or link-local IPv4 hosts are dialed, so a peer cannot steer
/// this device at an arbitrary internet host. Loopback would reach services on
/// this very device, so only tests set [allowLoopback].
bool isWebRtcLanHostAllowed(String host, {bool allowLoopback = false}) {
  final address = InternetAddress.tryParse(host);
  if (address == null || address.type != InternetAddressType.IPv4) return false;
  final b = address.rawAddress;
  if (b[0] == 10) return true;
  if (b[0] == 127) return allowLoopback;
  if (b[0] == 192 && b[1] == 168) return true;
  if (b[0] == 172 && b[1] >= 16 && b[1] <= 31) return true;
  if (b[0] == 169 && b[1] == 254) return true;
  return false;
}

/// Receiver side: a listener that accepts exactly one authenticated
/// connection, then closes.
class WebRTCLanListener {
  WebRTCLanListener._(this._server, this.token, this.transferId);

  final ServerSocket _server;
  final Uint8List token;
  final String transferId;
  bool _used = false;

  int get port => _server.port;

  static Future<WebRTCLanListener> bind({
    required String transferId,
    InternetAddress? address,
    Uint8List? token,
  }) async {
    final server =
        await ServerSocket.bind(address ?? InternetAddress.anyIPv4, 0);
    return WebRTCLanListener._(
        server, token ?? newWebRtcLanToken(), transferId);
  }

  /// Completes with the authenticated socket, or null if none connected within
  /// [timeout] or too many wrong tokens were presented. The listener is closed
  /// on return either way.
  Future<WebRTCLanFrameSocket?> acceptOne({
    Duration timeout = webRtcLanListenTimeout,
  }) async {
    final result = Completer<WebRTCLanFrameSocket?>();
    var bad = 0;
    final timer = Timer(timeout, () {
      if (!result.isCompleted) result.complete(null);
    });
    final sub = _server.listen((raw) async {
      if (_used || result.isCompleted) {
        raw.destroy();
        return;
      }
      final framed = WebRTCLanFrameSocket(raw)..start();
      try {
        final proof = await framed.readExact(32,
            timeout: const Duration(milliseconds: 1500));
        final expected = webRtcLanProof(token, _helloLabel, transferId);
        if (!_constantTimeEquals(proof, expected)) {
          framed.close();
          if (++bad >= _maxBadAttempts && !result.isCompleted) {
            result.complete(null);
          }
          return;
        }
        // Single use: claimed before anything else can race in.
        if (_used || result.isCompleted) {
          framed.close();
          return;
        }
        _used = true;
        framed.writeRaw(webRtcLanProof(token, _readyLabel, transferId));
        framed.startFraming();
        result.complete(framed);
      } catch (_) {
        framed.close();
      }
    });
    try {
      return await result.future;
    } finally {
      timer.cancel();
      await sub.cancel();
      await _server.close();
    }
  }

  Future<void> close() async {
    try {
      await _server.close();
    } catch (error) {
      // Already closed by acceptOne; closing twice is harmless.
      Zap.log('WebRTC LAN listener close: $error');
    }
  }
}

/// Sender side: dials the receiver's listener and proves it holds the token.
/// Returns null on any failure, including the [timeout].
Future<WebRTCLanFrameSocket?> connectWebRtcLan({
  required String host,
  required int port,
  required Uint8List token,
  required String transferId,
  Duration timeout = webRtcLanConnectTimeout,
  bool allowLoopback = false,
}) async {
  if (!isWebRtcLanHostAllowed(host, allowLoopback: allowLoopback) ||
      port <= 0 ||
      port > 65535) {
    return null;
  }
  final stopwatch = Stopwatch()..start();
  WebRTCLanFrameSocket? framed;
  try {
    final raw = await Socket.connect(host, port, timeout: timeout);
    framed = WebRTCLanFrameSocket(raw)..start();
    framed.writeRaw(webRtcLanProof(token, _helloLabel, transferId));
    final remaining = timeout - stopwatch.elapsed;
    if (remaining <= Duration.zero) throw TimeoutException('LAN connect');
    final reply = await framed.readExact(32, timeout: remaining);
    if (!_constantTimeEquals(
        reply, webRtcLanProof(token, _readyLabel, transferId))) {
      framed.close();
      return null;
    }
    framed.startFraming();
    return framed;
  } catch (_) {
    framed?.close();
    return null;
  }
}

/// The first private IPv4 address of a real (non-virtual) interface, which is
/// what the receiver advertises for the sender to dial.
Future<String?> webRtcLocalLanHost() async {
  try {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    String? fallback;
    for (final iface in interfaces) {
      final name = iface.name.toLowerCase();
      final virtual = const [
        'virtual',
        'vethernet',
        'wsl',
        'docker',
        'vmnet',
        'utun',
        'veth',
        'br-'
      ].any(name.contains);
      for (final address in iface.addresses) {
        if (!isWebRtcLanHostAllowed(address.address)) continue;
        if (!virtual) return address.address;
        fallback ??= address.address;
      }
    }
    return fallback;
  } catch (_) {
    return null;
  }
}
