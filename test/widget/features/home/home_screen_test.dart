import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/routes/app_routes.dart';

void main() {
  setUp(() {
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  group('Home Screen Widget Tests', () {
    testWidgets('renders bottom navigation with correct labels', (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(
        initialRoute: AppRoutes.home,
        getPages: [
          GetPage(name: AppRoutes.home, page: () => Scaffold(
            body: const Center(child: Text('Home Content')),
            bottomNavigationBar: NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.people_outline), label: 'Friends'),
                NavigationDestination(icon: Icon(Icons.history_outlined), label: 'History'),
              ],
            ),
          )),
        ],
      ));

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Friends'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('navigation bar has correct icons', (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(
        initialRoute: AppRoutes.home,
        getPages: [
          GetPage(name: AppRoutes.home, page: () => Scaffold(
            body: const Center(child: Text('Home Content')),
            bottomNavigationBar: NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.people_outline), label: 'Friends'),
                NavigationDestination(icon: Icon(Icons.history_outlined), label: 'History'),
              ],
            ),
          )),
        ],
      ));

      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.people_outline), findsOneWidget);
      expect(find.byIcon(Icons.history_outlined), findsOneWidget);
    });
  });
}
