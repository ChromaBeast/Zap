import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_service.dart';

void main() {
  group('TransferSessionReservationService', () {
    late _FakeTransferSessionService sessionService;
    late TransferSessionReservationService service;

    setUp(() {
      sessionService = _FakeTransferSessionService();
      service =
          TransferSessionReservationService(sessionService: sessionService);
    });

    test('reuses an in-flight reservation for the same target', () async {
      final first = service.reserveSession(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );
      final second = service.reserveSession(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );

      expect(identical(first, second), isTrue);
      final result = await first;
      expect(result.transferId, 'session-1');
      expect(sessionService.createCalls, 1);
    });

    test('consumes a reservation before creating a new session', () async {
      await service.reserveSession(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );

      final reserved = await service.consumeOrCreateSession(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );
      final fresh = await service.consumeOrCreateSession(
        recipientUid: 'user-2',
        recipientDeviceId: 'device-2',
        senderDeviceId: 'device-1',
      );

      expect(reserved.transferId, 'session-1');
      expect(fresh.transferId, 'session-2');
      expect(sessionService.createCalls, 2);
    });
  });
}

class _FakeTransferSessionService extends TransferSessionService {
  _FakeTransferSessionService()
      : super(
          authService: _FakeAuthService(),
          functions: _MockFirebaseFunctions(),
        );

  int createCalls = 0;

  @override
  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
  }) async {
    createCalls += 1;
    return TransferSessionCreateResult(
      transferId: 'session-$createCalls',
    );
  }
}

class _FakeAuthService extends AuthService {
  _FakeAuthService()
      : super(
          auth: _MockFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );
}

class _MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
