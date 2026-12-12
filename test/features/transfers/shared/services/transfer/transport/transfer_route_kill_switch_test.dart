import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_kill_switch.dart';

void main() {
  test('parses a comma-separated list, trimming and lowercasing', () {
    expect(parseDisabledTransferRoutes(' LAN_socket, nearby_native ,,'),
        {'lan_socket', 'nearby_native'});
    expect(parseDisabledTransferRoutes(''), isEmpty);
    expect(parseDisabledTransferRoutes(null), isEmpty);
  });

  test('removes disabled routes', () {
    expect(
      withoutDisabledRoutes<String>(
          ['lan_socket', 'webrtc_direct'], {'lan_socket'}, (id) => id),
      ['webrtc_direct'],
    );
  });

  test('fails open when every route would be disabled', () {
    final all = ['lan_socket', 'webrtc_direct'];
    expect(
      withoutDisabledRoutes<String>(
          all, {'lan_socket', 'webrtc_direct'}, (id) => id),
      all,
    );
  });

  test('returns an empty set when Firebase is not initialised', () {
    expect(activeDisabledTransferRoutes(), isEmpty);
  });
}
