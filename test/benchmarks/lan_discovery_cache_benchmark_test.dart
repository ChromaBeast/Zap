import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';

void main() {
  test('LAN discovery cache benchmark', () {
    const iterations = 50000;
    final endpoint = LanDiscoveredEndpoint(
      serviceName: 'AppResources LAN',
      host: '192.168.1.20',
      port: 31337,
      deviceId: 'device-1234',
      ownerUid: 'owner-5678',
      version: 1,
      displayName: 'Pixel Tablet',
      discoveredAt: DateTime.fromMillisecondsSinceEpoch(1710000000000),
    );
    final source = endpoint.toJson();
    final cache = <String, LanDiscoveredEndpoint>{endpoint.cacheKey: endpoint};

    final toJsonMicros = _benchmark(iterations, () {
      endpoint.toJson();
    });
    final fromJsonMicros = _benchmark(iterations, () {
      LanDiscoveredEndpoint.fromJson(source);
    });
    final lookupMicros = _benchmark(iterations, () {
      cache[endpoint.cacheKey];
    });

    expect(lookupMicros, lessThan(fromJsonMicros));

    // ignore: avoid_print
    print('Lan discovery cache benchmark');
    // ignore: avoid_print
    print('Iterations: $iterations');
    // ignore: avoid_print
    print(
        'toJson: ${_formatRate(iterations, toJsonMicros)} ops/s ($toJsonMicros us)');
    // ignore: avoid_print
    print(
        'fromJson: ${_formatRate(iterations, fromJsonMicros)} ops/s ($fromJsonMicros us)');
    // ignore: avoid_print
    print(
        'map lookup: ${_formatRate(iterations, lookupMicros)} ops/s ($lookupMicros us)');
  });
}

int _benchmark(int iterations, void Function() action) {
  for (var index = 0; index < 5000; index += 1) {
    action();
  }

  final stopwatch = Stopwatch()..start();
  for (var index = 0; index < iterations; index += 1) {
    action();
  }
  stopwatch.stop();
  return stopwatch.elapsedMicroseconds;
}

String _formatRate(int iterations, int elapsedMicros) {
  if (elapsedMicros == 0) {
    return 'inf';
  }
  final perSecond = iterations * 1000000 / elapsedMicros;
  return perSecond.toStringAsFixed(0);
}
