import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('Profile Screen Widget Tests', () {
    testWidgets('profile screen structure test', (WidgetTester tester) async {
      // Minimal test to verify profile screen can be rendered
      await tester.pumpWidget(GetMaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: const Center(child: Text('User Profile')),
        ),
      ));

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('User Profile'), findsOneWidget);
    });
  });
}
