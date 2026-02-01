import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:unishare_app/main.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';

import '../fakes.dart';
import '../mocks.dart';

class TestBinding extends Bindings {
  final FakeAuthService mockAuth;
  final MockDeviceService mockDevice;

  TestBinding(this.mockAuth, this.mockDevice);

  @override
  void dependencies() {
    Get.put<AuthService>(mockAuth, permanent: true);
    Get.put<DeviceService>(mockDevice, permanent: true);
  }
}

void main() {
  late FakeAuthService mockAuth;
  late MockDeviceService mockDevice;

  setUp(() {
    mockAuth = FakeAuthService();
    mockDevice = MockDeviceService();

    final voidCallback = InternalFinalCallback<void>(callback: () async {});
    when(mockAuth.onStart).thenReturn(voidCallback);
    when(mockAuth.onDelete).thenReturn(voidCallback);
    when(mockDevice.onStart).thenReturn(voidCallback);
    when(mockDevice.onDelete).thenReturn(voidCallback);

    // FakeAuthService handles user logic via Rx

    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('UniShareApp starts and shows LoginScreen by default', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      UniShareApp(initialBinding: TestBinding(mockAuth, mockDevice)),
    );

    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
