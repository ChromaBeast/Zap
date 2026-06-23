import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:mockito/mockito.dart';
import 'package:drift/native.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/database/database.dart';

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class _MockFirebaseDatabase extends Mock implements FirebaseDatabase {}
class _MockFirebaseAuth extends Mock implements FirebaseAuth {}
class _MockFirebaseFunctions extends Mock implements FirebaseFunctions {}

void main() {
  late AppDatabase db;
  late FriendsService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = FriendsService(
      firestore: _MockFirebaseFirestore(),
      rtdb: _MockFirebaseDatabase(),
      auth: _MockFirebaseAuth(),
      localDb: db,
      functions: _MockFirebaseFunctions(),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('FriendsService Unit Tests', () {
    test('initializes with empty signals', () {
      expect(service.friends, isEmpty);
      expect(service.incomingRequests, isEmpty);
      expect(service.outgoingRequests, isEmpty);
      expect(service.isLoading, isFalse);
    });
  });
}
