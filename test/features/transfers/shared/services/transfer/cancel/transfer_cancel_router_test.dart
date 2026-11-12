import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  setUp(() => Zap.testMode = true);

  test('the transport that owns the transfer cancels it', () async {
    final router = TransferCancelRouter();
    final asked = <String>[];
    router.register('lan', (id) async {
      asked.add('lan:$id');
      return false;
    });
    router.register('webrtc', (id) async {
      asked.add('webrtc:$id');
      return id == 't1';
    });

    expect(await router.cancel('t1'), isTrue);
    expect(asked, ['lan:t1', 'webrtc:t1']);
    expect(await router.cancel('unknown'), isFalse);
  });

  test('a throwing transport does not stop the others', () async {
    final router = TransferCancelRouter()
      ..register('broken', (_) async => throw StateError('boom'))
      ..register('nearby', (_) async => true);

    expect(await router.cancel('t1'), isTrue);
  });

  test('a replaced transport cannot unregister its successor', () async {
    final router = TransferCancelRouter();
    Future<bool> stale(String _) async => false;
    Future<bool> current(String _) async => true;
    router.register('lan', stale);
    router.register('lan', current);

    router.unregister('lan', stale);
    expect(await router.cancel('t1'), isTrue);

    router.unregister('lan', current);
    expect(router.transports, isEmpty);
  });
}
