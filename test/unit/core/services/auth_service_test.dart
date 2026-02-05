import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unishare_app/core/services/auth_service.dart';

// Generates a MockFirebaseAuth class
@GenerateMocks([
  FirebaseAuth,
  FirebaseFirestore,
  UserCredential,
  User,
  CollectionReference,
  DocumentReference
])
import 'auth_service_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockUserCredential mockUserCredential;
  late MockUser mockUser;
  late AuthService authService;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockUserCredential = MockUserCredential();
    mockUser = MockUser();
    
    // Stub MockUser
    when(mockUser.uid).thenReturn('user-123');
    when(mockUser.email).thenReturn('test@example.com');
    when(mockUser.displayName).thenReturn('Test User');
    when(mockUser.photoURL).thenReturn('https://example.com/photo.png');

    // Stub authStateChanges
    when(mockAuth.authStateChanges()).thenAnswer((_) => Stream.value(null));

    // Stub Firestore chain
    final mockCollection = MockCollectionReference<Map<String, dynamic>>();
    final mockDoc = MockDocumentReference<Map<String, dynamic>>();
    
    when(mockFirestore.collection(any)).thenReturn(mockCollection);
    when(mockCollection.doc(any)).thenReturn(mockDoc);
    when(mockDoc.set(any, any)).thenAnswer((_) async => {});

    authService = AuthService(auth: mockAuth, firestore: mockFirestore);
  });

  group('AuthService', () {
    test('signInAnonymously returns User on success', () async {
      // Arrange
      when(mockAuth.signInAnonymously())
          .thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockUser);

      // Act
      final user = await authService.signInAnonymously();

      // Assert
      expect(user, mockUser);
      verify(mockAuth.signInAnonymously()).called(1);
    });

    test('signInAnonymously returns null on failure', () async {
      // Arrange
      when(mockAuth.signInAnonymously())
          .thenThrow(FirebaseAuthException(code: 'error'));

      // Act
      final user = await authService.signInAnonymously();

      // Assert
      expect(user, null);
      verify(mockAuth.signInAnonymously()).called(1);
    });

    test('signInWithEmailAndPassword returns User on success', () async {
      when(mockAuth.signInWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockUser);

      final user = await authService.signInWithEmailAndPassword(
          'test@example.com', 'password');

      expect(user, mockUser);
      verify(mockAuth.signInWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .called(1);
    });

    test('createUserWithEmailAndPassword returns User on success', () async {
      when(mockAuth.createUserWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockUser);

      final user = await authService.createUserWithEmailAndPassword(
          'test@example.com', 'password');

      expect(user, mockUser);
      verify(mockAuth.createUserWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .called(1);
    });

    test('signOut calls FirebaseAuth.signOut', () async {
      // Arrange
      when(mockAuth.signOut()).thenAnswer((_) async => {});

      // Act
      await authService.signOut();

      // Assert
      verify(mockAuth.signOut()).called(1);
    });
  });
}
