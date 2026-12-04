import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_custom_ice_servers.dart';

void main() {
  test('custom TURN servers get no credentials unless their address has them',
      () {
    final servers = customIceServers([
      'stun:stun.example.com:3478',
      'turns:relay.example.com:5349?transport=tcp',
    ]);

    expect(servers, [
      {'urls': 'stun:stun.example.com:3478'},
      {'urls': 'turns:relay.example.com:5349?transport=tcp'},
    ]);
  });

  test('credentials written into a TURN address are used for that server only',
      () {
    final servers = customIceServers([
      'turns:al%40ice:s3cr%3Aet@relay.example.com:5349',
      'turn:relay2.example.com:3478',
    ]);

    expect(servers.first, {
      'urls': 'turns:relay.example.com:5349',
      'username': 'al@ice',
      'credential': 's3cr:et',
    });
    expect(servers.last, {'urls': 'turn:relay2.example.com:3478'});
  });

  test('ignores entries that are neither STUN nor TURN', () {
    expect(customIceServers(['https://example.com']), isEmpty);
  });
}
