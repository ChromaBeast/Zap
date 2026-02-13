import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/widgets/custom_button.dart';
import 'package:unishare_app/core/widgets/custom_text_field.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';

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

  group('LoginScreen Widget Tests', () {
    testWidgets('renders all input fields and buttons', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Verify screen title
      expect(find.text('UniShare'), findsOneWidget);
      
      // Verify welcome message
      expect(find.text('Welcome back, please login to your account.'), findsOneWidget);
      
      // Verify email and password fields
      expect(find.byType(CustomTextField), findsNWidgets(2));
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      
      // Verify login button
      expect(find.text('Login'), findsOneWidget);
      expect(find.byType(CustomButton), findsOneWidget);
      
      // Verify sign up link
      expect(find.text("Don't have an account? "), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
    });

    testWidgets('accepts email input', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Find email field and enter text
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      await tester.pump();

      expect(find.text('test@example.com'), findsOneWidget);
    });

    testWidgets('accepts password input', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Find password field and enter text
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      await tester.pump();

      // Password should be obscured, but controller should have the text
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('validates empty email field', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Tap login button without entering email
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('validates invalid email format', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Enter invalid email
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'invalidemail');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter a valid email'), findsOneWidget);
    });

    testWidgets('validates empty password field', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Enter valid email but no password
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('validates password length', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      // Enter valid email but short password
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, '12345');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('calls signInWithEmailAndPassword on valid form submission', 
        (WidgetTester tester) async {
      // Stub the sign-in method
      when(mockAuthService.signInWithEmailAndPassword(any, any))
          .thenAnswer((_) async => null);

      await tester.pumpWidget(GetMaterialApp(
        home: const LoginScreen(),
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const Scaffold(body: Text('Home Screen'))),
        ],
      ));

      // Enter valid credentials
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Verify the method was called with correct arguments
      verify(mockAuthService.signInWithEmailAndPassword('test@example.com', 'password123'))
          .called(1);
    });

    testWidgets('shows loading indicator during login', (WidgetTester tester) async {
      // Stub the sign-in method with a delay
      when(mockAuthService.signInWithEmailAndPassword(any, any))
          .thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return null;
      });

      await tester.pumpWidget(GetMaterialApp(
        home: const LoginScreen(),
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const Scaffold(body: Text('Home Screen'))),
        ],
      ));

      // Enter valid credentials
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pump();

      // Should show loading indicator
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      
      // Wait for completion
      await tester.pumpAndSettle();
    });

    testWidgets('navigates to signup screen when Sign Up is tapped', 
        (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(
        home: const LoginScreen(),
        getPages: [
          GetPage(name: AppRoutes.signup, page: () => const Scaffold(body: Text('Signup Screen'))),
        ],
      ));

      // Tap Sign Up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should navigate to signup screen
      expect(find.text('Signup Screen'), findsOneWidget);
    });

    testWidgets('has email icon', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      expect(find.byIcon(Icons.email_outlined), findsOneWidget);
    });

    testWidgets('has password lock icon', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('has share icon in header', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      expect(find.byIcon(Icons.share_outlined), findsOneWidget);
    });

    testWidgets('form is scrollable', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('handles successful login and navigation', (WidgetTester tester) async {
      // Stub the sign-in method
      when(mockAuthService.signInWithEmailAndPassword(any, any))
          .thenAnswer((_) async => null);

      await tester.pumpWidget(GetMaterialApp(
        home: const LoginScreen(),
        getPages: [
          GetPage(name: AppRoutes.home, page: () => const Scaffold(body: Text('Home Screen'))),
        ],
      ));

      // Enter valid credentials
      final emailField = find.byType(TextFormField).first;
      await tester.enterText(emailField, 'test@example.com');
      
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');
      
      // Tap login button
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      // Should navigate to home screen
      expect(find.text('Home Screen'), findsOneWidget);
    });
  });
}
