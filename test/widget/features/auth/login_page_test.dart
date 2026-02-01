import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';
import 'package:unishare_app/core/services/auth_service.dart';

import '../../../fakes.dart';
import '../../../mocks.dart';

void main() {
  late FakeAuthService mockAuth;

  setUp(() {
    mockAuth = FakeAuthService();
    // Stub lifecycle (MockAuthService methods need stubbing)
    final voidCallback = InternalFinalCallback<void>(callback: () async {});
    when(mockAuth.onStart).thenReturn(voidCallback);
    when(mockAuth.onDelete).thenReturn(voidCallback);

    // Reset Get to clean state
    Get.reset();
    // Inject Mock
    Get.put<AuthService>(mockAuth);
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));

    expect(find.text('UniShare'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    addTearDown(tester.view.resetPhysicalSize);
  });
}
