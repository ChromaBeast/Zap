import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart';

void main() {
  group('TurnCredentialsService', () {
    test('fetches credentials and reuses the cached value until expiry',
        () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
        enablePersistentCache: false,
      );

      functions.enqueueResult({
        'username': '1711803600:alice',
        'credential': 'credential-1',
        'expiresAt': DateTime(2026, 3, 30, 13).millisecondsSinceEpoch,
      });

      final first = await service.getCredentials();
      final second = await service.getCredentials();

      expect(first?.username, '1711803600:alice');
      expect(second?.credential, 'credential-1');
      expect(functions.calls, hasLength(1));
      expect(functions.calls.single.name, 'GetTurnCredentials');
      expect(functions.calls.single.parameters, {'ttlSeconds': 3600});
    });

    test('returns a still-valid cached credential when refresh fails',
        () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
        enablePersistentCache: false,
      );

      functions.enqueueResult({
        'username': '1711803600:alice',
        'credential': 'credential-1',
        'expiresAt': DateTime(2026, 3, 30, 12, 5).millisecondsSinceEpoch,
      });

      final initial = await service.getCredentials(
        ttl: const Duration(minutes: 5),
      );
      clock.value = DateTime(2026, 3, 30, 12, 4, 20);
      functions.throwOnCall = FirebaseFunctionsException(
        code: 'unavailable',
        message: 'backend unavailable',
      );

      final fallback = await service.getCredentials(
        force: true,
        ttl: const Duration(minutes: 5),
      );

      expect(initial?.credential, 'credential-1');
      expect(fallback?.credential, 'credential-1');
      expect(functions.calls, hasLength(2));
    });

    test('returns null without calling the backend when unauthenticated',
        () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        hasAuthenticatedUser: () => false,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
        enablePersistentCache: false,
      );

      final credentials = await service.getCredentials();

      expect(credentials, isNull);
      expect(functions.calls, isEmpty);
    });

    test(
        'returns cached credentials without calling the backend when unauthenticated',
        () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      var isAuthenticated = true;
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        hasAuthenticatedUser: () => isAuthenticated,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
        enablePersistentCache: false,
      );

      functions.enqueueResult({
        'username': '1711803600:alice',
        'credential': 'credential-1',
        'expiresAt': DateTime(2026, 3, 30, 13).millisecondsSinceEpoch,
      });

      final initial = await service.getCredentials();
      expect(initial?.credential, 'credential-1');

      isAuthenticated = false;

      final cached = await service.getCredentials(force: true);

      expect(cached?.credential, 'credential-1');
      expect(functions.calls, hasLength(1));
    });

    test('clears the cache explicitly', () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
        enablePersistentCache: false,
      );

      functions.enqueueResult({
        'username': '1711803600:alice',
        'credential': 'credential-1',
        'expiresAt': DateTime(2026, 3, 30, 13).millisecondsSinceEpoch,
      });
      functions.enqueueResult({
        'username': '1711807200:alice',
        'credential': 'credential-2',
        'expiresAt': DateTime(2026, 3, 30, 14).millisecondsSinceEpoch,
      });

      final initial = await service.getCredentials();
      service.clearCache();
      final refreshed = await service.getCredentials(force: true);

      expect(initial?.credential, 'credential-1');
      expect(refreshed?.credential, 'credential-2');
      expect(functions.calls, hasLength(2));
    });

    test('reports when cached credentials are close to expiry', () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
        enablePersistentCache: false,
      );

      functions.enqueueResult({
        'username': '1711803600:alice',
        'credential': 'credential-1',
        'expiresAt': DateTime(2026, 3, 30, 12, 10).millisecondsSinceEpoch,
      });

      await service.getCredentials(ttl: const Duration(minutes: 10));

      expect(
        service.cachedCredentialsExpireWithin(const Duration(minutes: 2)),
        isFalse,
      );

      clock.value = DateTime(2026, 3, 30, 12, 8, 30);

      expect(
        service.cachedCredentialsExpireWithin(const Duration(minutes: 2)),
        isTrue,
      );
    });

    test('retries on unauthenticated exception after calling authGuard',
        () async {
      final functions = _FakeFirebaseFunctions();
      final clock = _MutableClock(DateTime(2026, 3, 30, 12));
      var authGuardCalls = 0;
      final service = TurnCredentialsService(
        functions: functions,
        clock: clock.call,
        authGuard: ({bool requireVerifiedEmail = false}) async {
          authGuardCalls++;
        },
        enablePersistentCache: false,
      );

      functions.throwOnCallOnce = FirebaseFunctionsException(
        code: 'unauthenticated',
        message: 'unauthenticated user token expired',
      );
      functions.enqueueResult({
        'username': '1711803600:alice',
        'credential': 'credential-1',
        'expiresAt': DateTime(2026, 3, 30, 13).millisecondsSinceEpoch,
      });

      final credentials = await service.getCredentials();

      expect(credentials?.credential, 'credential-1');
      expect(authGuardCalls, 2);
      expect(functions.calls, hasLength(2));
    });
  });
}

class _MutableClock {
  _MutableClock(this.value);

  DateTime value;

  DateTime call() => value;
}

class _RecordedCallableCall {
  _RecordedCallableCall({
    required this.name,
    required this.parameters,
  });

  final String name;
  final Object? parameters;
}

class _FakeFirebaseFunctions extends Fake implements FirebaseFunctions {
  final calls = <_RecordedCallableCall>[];
  final _queuedResults = <Object?>[];
  FirebaseFunctionsException? throwOnCall;
  FirebaseFunctionsException? throwOnCallOnce;

  void enqueueResult(Object? data) {
    _queuedResults.add(data);
  }

  @override
  HttpsCallable httpsCallable(
    String name, {
    HttpsCallableOptions? options,
  }) {
    return _FakeHttpsCallable(
      onCall: (parameters) async {
        calls.add(_RecordedCallableCall(name: name, parameters: parameters));
        if (throwOnCallOnce != null) {
          final error = throwOnCallOnce;
          throwOnCallOnce = null;
          throw error!;
        }
        final error = throwOnCall;
        if (error != null) {
          throw error;
        }

        final data = _queuedResults.isEmpty ? null : _queuedResults.removeAt(0);
        return _FakeHttpsCallableResult<Object?>(data);
      },
    );
  }
}

class _FakeHttpsCallable extends Fake implements HttpsCallable {
  _FakeHttpsCallable({required this.onCall});

  final Future<HttpsCallableResult<Object?>> Function(Object? parameters)
      onCall;

  @override
  Future<HttpsCallableResult<T>> call<T>([Object? parameters]) async {
    final result = await onCall(parameters);
    return _FakeHttpsCallableResult<T>(result.data as T);
  }
}

class _FakeHttpsCallableResult<T> implements HttpsCallableResult<T> {
  _FakeHttpsCallableResult(this.data);

  @override
  final T data;
}
