import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_secure_channel.dart';

import 'lan_loopback_harness.dart' show ownerUid;

/// The socket a [RawLanPeer] writes to: encrypted once it has authenticated.
class RawLanSocket {
  RawLanSocket(this._socket);

  final Socket _socket;
  LanRecordSealer? _sealer;

  void add(List<int> bytes) {
    final sealer = _sealer;
    if (sealer == null) {
      _socket.add(bytes);
    } else {
      sealer.add(bytes);
    }
  }

  Future<void> flush() async {
    await _sealer?.drain();
    await _socket.flush();
  }

  Future<void> close() async {
    await flush();
    await _socket.close();
  }

  void destroy() => _socket.destroy();
}

class RawLanPeer {
  RawLanPeer(Socket raw) : socket = RawLanSocket(raw) {
    // A write the receiver has already hung up on is a test outcome, not a
    // crash: the reads below report the closed connection.
    raw.done.then<void>((_) {}, onError: (Object _) {});
    raw.listen((data) {
      final opener = _opener;
      if (opener == null) {
        _buffer.addAll(data);
      } else {
        opener.add(Uint8List.fromList(data));
      }
    }, onDone: _markClosed, onError: (Object _) => _markClosed());
  }

  final RawLanSocket socket;
  final _buffer = <int>[];
  var _closed = false;
  LanRecordOpener? _opener;
  Uint8List? _clientNonce;

  /// Sends a hello claiming to be the owner's 'sender' device.
  /// [fields] override the defaults, e.g. to offer an older version.
  Future<Map<String, dynamic>> hello({
    bool withAuth = true,
    Map<String, Object?> fields = const {},
  }) {
    final nonce = _clientNonce = LanDirectAuth.newNonce();
    send({
      'type': 'hello',
      'version': 1,
      'maxVersion': 4,
      if (withAuth) 'authVersion': 1,
      if (withAuth) 'clientNonce': base64Encode(nonce),
      'senderUid': ownerUid,
      'senderDeviceId': 'sender',
      'targetDeviceId': 'receiver',
      ...fields,
    });
    return read();
  }

  /// Proves knowledge of [key] and switches to encrypted records.
  Future<void> answer(Map<String, dynamic> challenge, Uint8List key) async {
    final serverNonce = base64Decode(challenge['serverNonce'] as String);
    final clientNonce = _clientNonce!;
    send({
      'type': 'auth_response',
      'proof': base64Encode(LanDirectAuth.proof(
        key,
        label: LanDirectAuth.senderLabel,
        clientNonce: clientNonce,
        serverNonce: serverNonce,
        senderDeviceId: 'sender',
        targetDeviceId: 'receiver',
      )),
    });
    final keys = await LanDirectAuth.streamKeys(key,
        clientNonce: clientNonce, serverNonce: serverNonce);
    _encrypt(send: keys.toReceiver, receive: keys.toSender);
  }

  /// Plays the receiver's side of the handshake against a real sender, using
  /// [key] as this receiver's published key. Returns the sender's hello.
  Future<Map<String, dynamic>> acceptSender(Uint8List key) async {
    final hello = await read();
    final clientNonce = LanDirectAuth.decodeNonce(hello['clientNonce'])!;
    final serverNonce = LanDirectAuth.newNonce();
    final senderId = hello['senderDeviceId'] as String;
    final targetId = hello['targetDeviceId'] as String;
    Uint8List proof(String label) => LanDirectAuth.proof(key,
        label: label,
        clientNonce: clientNonce,
        serverNonce: serverNonce,
        senderDeviceId: senderId,
        targetDeviceId: targetId);
    send({
      'type': 'auth_challenge',
      'senderDeviceId': targetId,
      'serverNonce': base64Encode(serverNonce),
      'proof': base64Encode(proof(LanDirectAuth.receiverLabel)),
    });
    final response = await read();
    expect(
        LanDirectAuth.proofMatches(
            proof(LanDirectAuth.senderLabel), response['proof']),
        isTrue);
    final keys = await LanDirectAuth.streamKeys(key,
        clientNonce: clientNonce, serverNonce: serverNonce);
    _encrypt(send: keys.toSender, receive: keys.toReceiver);
    return hello;
  }

  void _encrypt({required Uint8List send, required Uint8List receive}) {
    socket._sealer =
        LanRecordSealer(LanDirectAuth.newCipher(send), socket._socket.add);
    final opener = _opener = LanRecordOpener(
      LanDirectAuth.newCipher(receive),
      onPlain: _buffer.addAll,
      onError: (Object _) => _closed = true,
    );
    if (_buffer.isNotEmpty) {
      final leftover = Uint8List.fromList(_buffer);
      _buffer.clear();
      opener.add(leftover);
    }
  }

  /// Waits for records still being decrypted, so their frames stay readable.
  Future<void> _markClosed() async {
    await _opener?.idle;
    _closed = true;
  }

  /// Whether the receiver has closed the connection.
  bool get closed => _closed;

  void send(Map<String, Object?> frame) {
    final payload = utf8.encode(jsonEncode(frame));
    socket
        .add((ByteData(4)..setUint32(0, payload.length)).buffer.asUint8List());
    socket.add(payload);
  }

  Future<Map<String, dynamic>> read() async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(deadline)) {
      if (_buffer.length >= 4) {
        final length =
            ByteData.sublistView(Uint8List.fromList(_buffer.sublist(0, 4)))
                .getUint32(0);
        if (_buffer.length >= 4 + length) {
          final body = utf8.decode(_buffer.sublist(4, 4 + length));
          _buffer.removeRange(0, 4 + length);
          return jsonDecode(body) as Map<String, dynamic>;
        }
      }
      if (_closed) throw StateError('Receiver closed the connection');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw TimeoutException('No frame from receiver');
  }

  /// Reads exactly [length] raw bytes (a file body, not a frame).
  Future<List<int>> readRaw(int length) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(deadline)) {
      if (_buffer.length >= length) {
        final bytes = _buffer.sublist(0, length);
        _buffer.removeRange(0, length);
        return bytes;
      }
      if (_closed) throw StateError('Peer closed the connection');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw TimeoutException('No body from peer');
  }

  /// Offers a file and returns the receiver's decision frame.
  Future<Map<String, dynamic>> offer(String name, List<int> bytes,
      {String? sha256Override}) {
    send({
      'type': 'file_offer',
      'transferId': 'raw_$name',
      'fileName': name,
      'size': bytes.length,
      'sha256': sha256Override ?? sha256.convert(bytes).toString(),
    });
    return read();
  }
}
