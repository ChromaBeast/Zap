import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/models/history_peer_label.dart';

void main() {
  const uuid = 'DFEDACC2-1534-4B9C-A0BD-3D6634DE1A2B';

  test('keeps a stored display name', () {
    expect(historyPeerLabel('  Ann  '), 'Ann');
  });

  test('maps an own-device id to its name, ignoring case', () {
    expect(
      historyPeerLabel(uuid,
          devices: [(id: uuid.toLowerCase(), name: 'Mac mini')]),
      'Mac mini',
    );
  });

  test('hides an unresolved raw device id', () {
    expect(historyPeerLabel(uuid), isEmpty);
    expect(historyPeerLabel(uuid, devices: [(id: uuid, name: '  ')]), isEmpty);
  });

  test('empty input stays empty', () {
    expect(historyPeerLabel('   '), isEmpty);
  });
}
