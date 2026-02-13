import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/widgets/custom_button.dart';
import 'package:unishare_app/core/widgets/custom_text_field.dart';
import 'package:unishare_app/features/auth/screens/signup_screen.dart';

import '../../../mocks.mocks.dart';

void main() {
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    
    // Stub GetX lifecycle methods
    when(mockAuthService.onStart).thenReturn(
      InternalFinalCallback<void>(callback: () async {})
    );
    when(mockAuthService.onDelete).thenReturn(
      InternalFinalCallback<void>(callback: () async {})
    );
    
    Get.reset();
    Get.put<AuthService>(mockAuthService);
  });

  tearDown(() {
    Get.reset();
  });

  group('SignupScreen Widget Tests', () {
    testWidgets('renders all input fields and buttons', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Verify screen title
      expect(find.text('Create Account'), findsOneWidget);
      
      // Verify subtitle
      expect(find.text('Join UniShare today.'), findsOneWidget);
      
      // Verify username, email and password fields
      expect(find.byType(CustomTextField), findsNWidgets(3));
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      
      // Verify sign up button
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.byType(CustomButton), findsOneWidget);
      
      // Verify login link
      expect(find.text("Already have an account? "), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      
      // Verify back button
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('accepts username input', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Find username field and enter text
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      await tester.pump();

      expect(find.text('testuser'), findsOneWidget);
    });

    testWidgets('accepts email input', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Find email field and enter text
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      expect(find.text('test@example.com'), findsOneWidget);
    });

    testWidgets('accepts password input', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Find password field and enter text
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      await tester.pump();

      // Password should be obscured, but controller should have the text
      expect(find.byType(TextFormField), findsNWidgets(3));
    });

    testWidgets('validates empty username field', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button without entering username
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter a username'), findsOneWidget);
    });

    testWidgets('validates empty email field', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Enter username but no email
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('validates invalid email format', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Enter username and invalid email
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'invalidemail');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('validates empty password field', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Enter username and email but no password
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'test@example.com');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('validates password length', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Enter username, email and short password
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, '12345');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('calls createUserWithEmailAndPassword on valid form submission', 
        (WidgetTester tester) async {
      // Stub the methods
      when(mockAuthService.createUserWithEmailAndPassword(any, any))
          .thenAnswer((_) async => null);
      when(mockAuthService.updateDisplayName(any))
          .thenAnswer((_) async {});

      await tester.pumpWidget(GetMaterialApp(
        home: const SignupScreen(),
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const Scaffold(body: Text('Home Screen'))),
        ],
      ));

      // Enter valid credentials
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Verify the methods were called with correct arguments
      verify(mockAuthService.createUserWithEmailAndPassword('test@example.com', 'password123'))
          .called(1);
      verify(mockAuthService.updateDisplayName('testuser')).called(1);
    });

    testWidgets('shows loading indicator during signup', (WidgetTester tester) async {
      // Stub the methods with a delay
      when(mockAuthService.createUserWithEmailAndPassword(any, any))
          .thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return null;
      });
      when(mockAuthService.updateDisplayName(any))
          .thenAnswer((_) async {});

      await tester.pumpWidget(GetMaterialApp(
        home: const SignupScreen(),
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const Scaffold(body: Text('Home Screen'))),
        ],
      ));

      // Enter valid credentials
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pump();

      // Should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      
      // Wait for completion
      await tester.pumpAndSettle();
    });

    testWidgets('navigates back when back button is tapped', 
        (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(
        home: const Scaffold(body: Text('Previous Screen')),
        getPages: [
          GetPage(name: '/signup', page: () => const SignupScreen()),
        ],
      ));

      // Navigate to signup screen
      Get.toNamed('/signup');
      await tester.pumpAndSettle();

      // Verify we're on signup screen
      expect(find.text('Create Account'), findsOneWidget);

      // Tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Should navigate back
      expect(find.text('Previous Screen'), findsOneWidget);
    });

    testWidgets('navigates back when Login button is tapped', 
        (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(
        home: const Scaffold(body: Text('Login Screen')),
        getPages: [
          GetPage(name: '/signup', page: () => const SignupScreen()),
        ],
      ));

      // Navigate to signup screen
      Get.toNamed('/signup');
      await tester.pumpAndSettle();

      // Verify we're on signup screen
      expect(find.text('Create Account'), findsOneWidget);

      // Scroll to make Login button visible
      await tester.dragUntilVisible(
        find.text('Login'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap Login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should navigate back
      expect(find.text('Login Screen'), findsOneWidget);
    });

    testWidgets('has username icon', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('has email icon', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      expect(find.byIcon(Icons.email_outlined), findsOneWidget);
    });

    testWidgets('has password lock icon', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('form is scrollable', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('handles successful signup and navigation', (WidgetTester tester) async {
      // Stub the methods
      when(mockAuthService.createUserWithEmailAndPassword(any, any))
          .thenAnswer((_) async => null);
      when(mockAuthService.updateDisplayName(any))
          .thenAnswer((_) async {});

      await tester.pumpWidget(GetMaterialApp(
        home: const SignupScreen(),
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const Scaffold(body: Text('Home Screen'))),
        ],
      ));

      // Enter valid credentials
      final usernameField = find.byType(TextFormField).first;
      await tester.enterText(usernameField, 'testuser');
      
      final emailField = find.byType(TextFormField).at(1);
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      
      // Scroll to make button visible
      await tester.dragUntilVisible(
        find.text('Sign Up'),
        find.byType(SingleChildScrollView),
        const Offset(0, -50),
      );

      // Tap sign up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should navigate to home screen
      expect(find.text('Home Screen'), findsOneWidget);
    });
  });
}
