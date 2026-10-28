import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';

void main() {
  group('TransferSessionService', () {
    test('uses the backend expiry when creating a session record', () async {
      final functions = _FakeFirebaseFunctions();
      final authService = _FakeAuthService();
      final expectedExpiry = DateTime(2026, 4, 12, 18).millisecondsSinceEpoch;
      functions.enqueueResult({
        'transferId': 'session-1',
        'expiresAt': expectedExpiry,
        'authorizationMode': 'friends',
      });

      final service = TransferSessionService(
        functions: functions,
        authService: authService,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
      );

      final result = await service.createSessionResult(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );

      expect(result.transferId, 'session-1');
      expect(result.sessionRecord?.expiresAt, expectedExpiry);
      expect(functions.calls.single.name, 'CreateTransferSession');
    });

    test(
        'refreshes auth and retries once when session creation is unauthenticated',
        () async {
      final functions = _FakeFirebaseFunctions();
      final authService = _FakeAuthService();
      var authGuardCalls = 0;
      functions
        ..enqueueError(
          FirebaseFunctionsException(
            code: 'unauthenticated',
            message: 'missing auth token',
          ),
        )
        ..enqueueResult({
          'transferId': 'session-2',
          'expiresAt': DateTime(2026, 4, 12, 18).millisecondsSinceEpoch,
          'authorizationMode': 'friends',
        });

      final service = TransferSessionService(
        functions: functions,
        authService: authService,
        authGuard: ({bool requireVerifiedEmail = false}) async {
          authGuardCalls += 1;
        },
      );

      final result = await service.createSessionResult(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );

      expect(result.transferId, 'session-2');
      expect(functions.calls, hasLength(2));
      expect(authGuardCalls, 2);
    });

    test('throttles keepalive calls while a transfer stays active', () async {
      final functions = _FakeFirebaseFunctions();
      final authService = _FakeAuthService();
      functions.enqueueResult({
        'expiresAt': DateTime(2026, 4, 12, 18).millisecondsSinceEpoch,
      });

      final service = TransferSessionService(
        functions: functions,
        authService: authService,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
      );

      await service.keepAliveActiveSession('session-1');
      await service.keepAliveActiveSession('session-1');

      expect(functions.calls, hasLength(1));
      expect(functions.calls.single.name, 'KeepTransferSessionAlive');
      expect(functions.calls.single.parameters, {'transferId': 'session-1'});
    });

    test('skips keepalive when the session is not authenticated', () async {
      final functions = _FakeFirebaseFunctions();
      final authService = _FakeAuthService(verified: false);
      final service = TransferSessionService(
        functions: functions,
        authService: authService,
        authGuard: ({bool requireVerifiedEmail = false}) async {},
      );

      await service.keepAliveActiveSession('session-1');

      expect(functions.calls, isEmpty);
    });

    test('cancels a session and swallows backend failures', () async {
      final functions = _FakeFirebaseFunctions()
        ..enqueueResult({'transferId': 'session-1', 'cancelled': true})
        ..enqueueError(
          FirebaseFunctionsException(code: 'internal', message: 'down'),
        );
      final service = TransferSessionService(
        functions: functions,
        authService: _FakeAuthService(),
        authGuard: ({bool requireVerifiedEmail = false}) async {},
      );

      await service.cancelSession('session-1');
      await service.cancelSession('session-2');

      expect(functions.calls.map((call) => call.name),
          ['CancelTransferSession', 'CancelTransferSession']);
      expect(functions.calls.first.parameters, {'transferId': 'session-1'});
    });
  });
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
  final _queuedOutcomes = <Object?>[];
  FirebaseFunctionsException? throwOnCall;

  void enqueueResult(Object? data) {
    _queuedOutcomes.add(data);
  }

  void enqueueError(FirebaseFunctionsException error) {
    _queuedOutcomes.add(error);
  }

  @override
  HttpsCallable httpsCallable(
    String name, {
    HttpsCallableOptions? options,
  }) {
    return _FakeHttpsCallable(
      onCall: (parameters) async {
        calls.add(_RecordedCallableCall(name: name, parameters: parameters));
        final error = throwOnCall;
        if (error != null) {
          throw error;
        }

        final data =
            _queuedOutcomes.isEmpty ? null : _queuedOutcomes.removeAt(0);
        if (data is FirebaseFunctionsException) {
          throw data;
        }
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

class _FakeAuthService extends AuthService {
  _FakeAuthService({this.verified = true})
      : super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  final bool verified;
  final User _user = _FakeUser();

  @override
  User? get currentUser => _user;

  @override
  bool get hasVerifiedSession => verified;
}

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'user-1';
}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
