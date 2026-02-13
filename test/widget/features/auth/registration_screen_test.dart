import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth_service.dart';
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

  group('Registration Screen Widget Tests', () {
    testWidgets('renders all required elements', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Join UniShare today.'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('validates form fields', (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SignupScreen()));

      // Scroll to and tap sign up button
      await tester.ensureVisible(find.text('Sign Up'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Should show validation errors
      expect(find.text('Please enter a username'), findsOneWidget);
    });

    testWidgets('submits form with valid data', (WidgetTester tester) async {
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

      // Enter valid data
      await tester.enterText(find.byType(TextFormField).first, 'testuser');
      await tester.enterText(find.byType(TextFormField).at(1), 'test@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'password123');

      // Scroll to and tap sign up button
      await tester.ensureVisible(find.text('Sign Up'));
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Verify auth service was called
      verify(mockAuthService.createUserWithEmailAndPassword('test@example.com', 'password123')).called(1);
      verify(mockAuthService.updateDisplayName('testuser')).called(1);
    });

    testWidgets('navigates back on back button tap', (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(
        home: const Scaffold(body: Text('Previous Screen')),
        getPages: [
          GetPage(name: '/signup', page: () => const SignupScreen()),
        ],
      ));

      Get.toNamed('/signup');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.text('Previous Screen'), findsOneWidget);
    });
  });
}
