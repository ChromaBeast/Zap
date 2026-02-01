import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:unishare_app/core/services/auth_service.dart';

// Generates a MockFirebaseAuth class
@GenerateMocks([FirebaseAuth, UserCredential, User])
import 'auth_service_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockUserCredential mockUserCredential;
  late MockUser mockUser;
  late AuthService authService;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockUserCredential = MockUserCredential();
    mockUser = MockUser();
    authService = AuthService(auth: mockAuth);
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
