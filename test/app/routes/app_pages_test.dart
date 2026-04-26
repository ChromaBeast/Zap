import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/routes/app_pages.dart';
import 'package:zap/app/routes/app_routes.dart';

void main() {
  test('registers onboarding as a navigable route', () {
    final routeNames = AppPages.routes.map((route) => route.name).toSet();

    expect(routeNames, contains(AppRoutes.onboarding));
    expect(routeNames, contains(AppRoutes.root));
  });
}
