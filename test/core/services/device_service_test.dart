import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:unishare_app/core/services/device_service.dart';

@GenerateMocks([FirebaseAuth, FirebaseDatabase, DatabaseReference, User])
import 'device_service_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseDatabase mockDb;
  late DeviceService service;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockDb = MockFirebaseDatabase();

    // Stub authStateChanges
    when(mockAuth.authStateChanges()).thenAnswer((_) => Stream.value(null));

    // We can't easily test the private methods without more refactoring,
    // but we can test initialization behavior.
  });

  test('DeviceService should listen to auth changes on init', () {
    service = DeviceService(auth: mockAuth, db: mockDb);
    service.onInit(); // Manually trigger onInit for testing
    verify(mockAuth.authStateChanges()).called(1);
  });
}
