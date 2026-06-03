import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

void main() {
  group('TransferRequestService', () {
    test('cancels the auth listener on close', () async {
      final authService = _TrackingAuthService();
      final service = TransferRequestService(
        authService: authService,
        db: _MockFirebaseDatabase(),
        firestore: _MockFirebaseFirestore(),
        functions: _MockFirebaseFunctions(),
      );

      service.onInit();
      expect(authService.activeListeners, 1);

      service.onClose();
      expect(authService.activeListeners, 0);
    });

    test(
        'refreshes auth and retries once when request creation is unauthenticated',
        () async {
      final functions = _FakeFirebaseFunctions()
        ..enqueueError(
          FirebaseFunctionsException(
            code: 'unauthenticated',
            message: 'missing auth token',
          ),
        )
        ..enqueueResult({'requestId': 'request-1'});
      final authService = _SignedInAuthService();
      var authGuardCalls = 0;
      final service = TransferRequestService(
        authService: authService,
        db: _MockFirebaseDatabase(),
        firestore: _MockFirebaseFirestore(),
        functions: functions,
        authGuard: ({bool requireVerifiedEmail = false}) async {
          authGuardCalls += 1;
        },
      );

      final requestId = await service.sendRequest(
        recipientUid: 'recipient-1',
        fileName: 'sample.txt',
        fileSize: 12,
      );

      expect(requestId, 'request-1');
      expect(functions.calls, hasLength(2));
      expect(functions.calls.map((call) => call.name), [
        'CreateTransferRequest',
        'CreateTransferRequest',
      ]);
      expect(authGuardCalls, 2);
    });
  });
}

class _TrackingAuthService extends AuthService {
  _TrackingAuthService()
      : super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  int activeListeners = 0;

  @override
  Stream<User?> get userChanges => Stream<User?>.multi((controller) {
        activeListeners += 1;
        controller.onCancel = () {
          activeListeners -= 1;
        };
      });
}

class _SignedInAuthService extends AuthService {
  _SignedInAuthService()
      : super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  final User _user = _FakeUser();

  @override
  User? get currentUser => _user;
}

class _FakeFirebaseFunctions extends Fake implements FirebaseFunctions {
  final calls = <_RecordedCallableCall>[];
  final _queuedOutcomes = <Object?>[];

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

class _RecordedCallableCall {
  _RecordedCallableCall({
    required this.name,
    required this.parameters,
  });

  final String name;
  final Object? parameters;
}

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'sender-1';
}

class _MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class _MockFirebaseDatabase extends Mock implements FirebaseDatabase {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}
