import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/cloud_functions/cloud_functions_warmup.dart';

void main() {
  test('pings every send-path function with the warmup flag', () async {
    final calls = <String>[];
    final warmup = CloudFunctionsWarmup(
      invoke: (name, data) async {
        expect(data, {'warmup': true});
        calls.add(name);
      },
      isReady: () => true,
    );
    await warmup.warm();
    expect(calls, CloudFunctionsWarmup.sendPathFunctions);
  });

  test('throttles repeat warm-ups until the interval passes', () async {
    var now = DateTime(2026, 1, 1);
    var count = 0;
    final warmup = CloudFunctionsWarmup(
      invoke: (name, data) async => count++,
      clock: () => now,
      isReady: () => true,
    );
    await warmup.warm();
    await warmup.warm();
    expect(count, CloudFunctionsWarmup.sendPathFunctions.length);
    now = now.add(CloudFunctionsWarmup.minInterval);
    await warmup.warm();
    expect(count, CloudFunctionsWarmup.sendPathFunctions.length * 2);
  });

  test('does nothing before Firebase is ready and swallows failures', () async {
    var count = 0;
    await CloudFunctionsWarmup(
      invoke: (name, data) async => count++,
      isReady: () => false,
    ).warm();
    expect(count, 0);

    await CloudFunctionsWarmup(
      invoke: (name, data) async => throw StateError('offline'),
      isReady: () => true,
    ).warm();
  });
}
