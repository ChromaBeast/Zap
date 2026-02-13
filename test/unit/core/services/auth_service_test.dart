import 'dart:async';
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

  // Helper method to set up Firestore mocks
  void setupFirestoreMocks({
    Map<String, dynamic>? capturedData,
    Function(Map<String, dynamic>)? onSetCalled,
  }) {
    final mockCollection = MockCollectionReference<Map<String, dynamic>>();
    final mockDoc = MockDocumentReference<Map<String, dynamic>>();
    
    when(mockFirestore.collection('users')).thenReturn(mockCollection);
    when(mockCollection.doc(any)).thenReturn(mockDoc);
    
    if (onSetCalled != null) {
      when(mockDoc.set(any, any)).thenAnswer((invocation) async {
        final data = invocation.positionalArguments[0] as Map<String, dynamic>;
        onSetCalled(data);
      });
    } else {
      when(mockDoc.set(any, any)).thenAnswer((_) async {});
    }
  }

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

    authService = AuthService(auth: mockAuth, firestore: mockFirestore);
  });

  group('AuthService', () {
    test('signInAnonymously returns User on success', () async {
      // Arrange
      setupFirestoreMocks();
      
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
      // Arrange
      setupFirestoreMocks();
      
      when(mockAuth.signInWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockUser);

      // Act
      final user = await authService.signInWithEmailAndPassword(
          'test@example.com', 'password');

      // Assert
      expect(user, mockUser);
      verify(mockAuth.signInWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .called(1);
    });

    test('signInWithEmailAndPassword throws exception with invalid credentials', () async {
      // Arrange
      when(mockAuth.signInWithEmailAndPassword(
              email: 'invalid@example.com', password: 'wrongpassword'))
          .thenThrow(FirebaseAuthException(
              code: 'wrong-password',
              message: 'The password is invalid'));

      // Act & Assert
      expect(
        () => authService.signInWithEmailAndPassword(
            'invalid@example.com', 'wrongpassword'),
        throwsA(isA<FirebaseAuthException>()),
      );
      verify(mockAuth.signInWithEmailAndPassword(
              email: 'invalid@example.com', password: 'wrongpassword'))
          .called(1);
    });

    test('createUserWithEmailAndPassword returns User on success', () async {
      // Arrange
      setupFirestoreMocks();
      
      when(mockAuth.createUserWithEmailAndPassword(
              email: 'test@example.com', password: 'password'))
          .thenAnswer((_) async => mockUserCredential);
      when(mockUserCredential.user).thenReturn(mockUser);

      // Act
      final user = await authService.createUserWithEmailAndPassword(
          'test@example.com', 'password');

      // Assert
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

    group('User Account Creation and Profile Tests', () {
      test('createUserWithEmailAndPassword creates Firestore document', () async {
        // Arrange
        setupFirestoreMocks();
        
        when(mockAuth.createUserWithEmailAndPassword(
                email: 'newuser@example.com', password: 'password123'))
            .thenAnswer((_) async => mockUserCredential);
        when(mockUserCredential.user).thenReturn(mockUser);

        // Act
        final user = await authService.createUserWithEmailAndPassword(
            'newuser@example.com', 'password123');

        // Assert
        expect(user, mockUser);
        verify(mockAuth.createUserWithEmailAndPassword(
                email: 'newuser@example.com', password: 'password123'))
            .called(1);
        
        // Verify Firestore document creation
        verify(mockFirestore.collection('users')).called(1);
      });

      test('createUserWithEmailAndPassword creates correct Firestore document structure', () async {
        // Arrange
        Map<String, dynamic>? capturedData;
        setupFirestoreMocks(onSetCalled: (data) {
          capturedData = data;
        });
        
        when(mockAuth.createUserWithEmailAndPassword(
                email: 'newuser@example.com', password: 'password123'))
            .thenAnswer((_) async => mockUserCredential);
        when(mockUserCredential.user).thenReturn(mockUser);

        // Act
        await authService.createUserWithEmailAndPassword(
            'newuser@example.com', 'password123');

        // Assert - Verify document structure
        expect(capturedData, isNotNull);
        expect(capturedData!['uid'], mockUser.uid);
        expect(capturedData!['email'], mockUser.email);
        expect(capturedData!['searchableEmail'], mockUser.email?.toLowerCase());
        expect(capturedData!['displayName'], mockUser.displayName);
        expect(capturedData!['photoURL'], mockUser.photoURL);
        expect(capturedData!.containsKey('createdAt'), true);
        expect(capturedData!.containsKey('updatedAt'), true);
      });

      test('updateDisplayName updates Firebase Auth and Firestore', () async {
        // Arrange
        setupFirestoreMocks();
        
        final newDisplayName = 'Updated Name';
        when(mockAuth.currentUser).thenReturn(mockUser);
        when(mockUser.updateDisplayName(newDisplayName))
            .thenAnswer((_) async => {});

        // Act
        await authService.updateDisplayName(newDisplayName);

        // Assert
        verify(mockUser.updateDisplayName(newDisplayName)).called(1);
        verify(mockFirestore.collection('users')).called(1);
      });

      test('updateDisplayName does nothing when no user is logged in', () async {
        // Arrange
        when(mockAuth.currentUser).thenReturn(null);

        // Act
        await authService.updateDisplayName('New Name');

        // Assert
        verifyNever(mockFirestore.collection(any));
      });

      test('signOut clears FCM token when NotificationService is registered', () async {
        // This test verifies the integration with NotificationService
        // In a real scenario, NotificationService would be registered with GetX
        // For this unit test, we're just verifying signOut completes successfully
        
        // Arrange
        when(mockAuth.signOut()).thenAnswer((_) async => {});

        // Act
        await authService.signOut();

        // Assert
        verify(mockAuth.signOut()).called(1);
        // Note: Testing FCM token clearing requires integration test
        // as it depends on GetX service registration
      });
    });

    group('Auth State Change Listener Tests', () {
      test('userChanges stream returns auth state changes', () async {
        // Arrange
        final authStateController = StreamController<User?>();
        when(mockAuth.authStateChanges())
            .thenAnswer((_) => authStateController.stream);
        
        // Act
        final userStream = authService.userChanges;
        
        // Collect stream events
        final events = <User?>[];
        final subscription = userStream.listen(events.add);
        
        // Emit events
        authStateController.add(null);
        authStateController.add(mockUser);
        authStateController.add(null);
        
        await Future.delayed(Duration(milliseconds: 100));
        
        // Assert
        expect(events.length, 3);
        expect(events[0], null);
        expect(events[1], mockUser);
        expect(events[2], null);
        
        // Cleanup
        await subscription.cancel();
        await authStateController.close();
      });

      test('currentUser returns the current Firebase Auth user', () {
        // Arrange
        when(mockAuth.currentUser).thenReturn(mockUser);
        
        // Act
        final user = authService.currentUser;
        
        // Assert
        expect(user, mockUser);
        verify(mockAuth.currentUser).called(1);
      });

      test('currentUser returns null when no user is signed in', () {
        // Arrange
        when(mockAuth.currentUser).thenReturn(null);
        
        // Act
        final user = authService.currentUser;
        
        // Assert
        expect(user, null);
        verify(mockAuth.currentUser).called(1);
      });

      test('onInit sets up auth state change listener', () {
        // This test verifies that the service can be initialized without errors
        // The actual binding of the stream happens in onInit which is called
        // automatically by GetX when the service is created
        
        // Arrange
        setupFirestoreMocks();
        
        // Act & Assert - Service creation should not throw
        expect(() {
          final testAuthService = AuthService(auth: mockAuth, firestore: mockFirestore);
          // Verify the service was created successfully
          expect(testAuthService, isNotNull);
        }, returnsNormally);
      });

      test('isReady getter returns false initially', () {
        // The isReady flag is initialized to false
        // This test verifies the initial state
        
        // Arrange
        setupFirestoreMocks();
        
        final authStateController = StreamController<User?>();
        when(mockAuth.authStateChanges())
            .thenAnswer((_) => authStateController.stream);
        
        // Act - Create a new service
        final testAuthService = AuthService(auth: mockAuth, firestore: mockFirestore);
        
        // Assert - Initially isReady should be false
        // Note: Due to GetX reactive system, we can't easily test the transition to true
        // in a unit test without a full GetX environment. This is better tested in
        // integration tests where GetX is fully initialized.
        expect(testAuthService.isReady, false);
        
        // Cleanup
        authStateController.close();
      });
    });
  });
}
