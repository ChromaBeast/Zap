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

class _MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

class _MockFirebaseDatabase extends Mock implements FirebaseDatabase {}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}
