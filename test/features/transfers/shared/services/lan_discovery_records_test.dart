import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';

LanDiscoveredEndpoint _endpoint(String deviceId, DateTime seenAt) =>
    LanDiscoveredEndpoint(
      serviceName: 'Zap LAN',
      host: '192.168.1.20',
      port: 31337,
      deviceId: deviceId,
      ownerUid: 'tag',
      version: 1,
      displayName: 'Zap LAN',
      discoveredAt: seenAt,
    );

void main() {
  test('a TXT value that is not UTF-8 reads as missing', () {
    expect(decodeLanTxtValue(Uint8List.fromList([0xff, 0xfe])), isNull);
    expect(decodeLanTxtValue(null), isNull);
    expect(decodeLanTxtValue(Uint8List.fromList(utf8.encode(' id '))), 'id');
  });

  test('saving endpoints drops stale and unreadable entries', () {
    final now = DateTime(2026, 12, 28, 12);
    final fresh = _endpoint('fresh', now.subtract(const Duration(seconds: 5)));
    final stale = _endpoint('stale', now.subtract(const Duration(minutes: 5)));
    final added = _endpoint('added', now);
    final merged = mergeLanEndpointCache(
      {
        fresh.cacheKey: fresh.toJson(),
        stale.cacheKey: stale.toJson(),
        'junk': 'text',
        'bad time': {...fresh.toJson(), 'discoveredAt': 1 << 62},
        'no host': {'discoveredAt': now.millisecondsSinceEpoch},
      },
      {added.cacheKey: added},
      now,
    );
    expect(merged.keys, [fresh.cacheKey, added.cacheKey]);
  });

  test('stored endpoints stay within the limit, newest first', () {
    final now = DateTime(2026, 12, 28, 12);
    Map<String, LanDiscoveredEndpoint> many(String prefix) => {
          for (var i = 0; i < LanDiscoveryService.maxOwnEndpoints; i++)
            _endpoint('$prefix$i', now).cacheKey: _endpoint('$prefix$i', now),
        };
    final added = many('new');
    final merged = mergeLanEndpointCache(
      many('old').map((key, value) => MapEntry(key, value.toJson())),
      added,
      now,
    );
    expect(merged.keys, added.keys);
  });
}
