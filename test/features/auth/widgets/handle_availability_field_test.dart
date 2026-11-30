import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/widgets/handle_availability_field.dart';

class _HandleOperations implements AccountHandleOperations {
  _HandleOperations(this.available);

  final bool available;
  int checks = 0;

  @override
  Future<bool> isAvailable(String handle) async {
    checks++;
    return available;
  }

  @override
  Future<String> claim({
    required String handle,
    String? displayName,
    bool? handleSearchEnabled,
  }) async =>
      handle;

  @override
  Future<String?> currentHandle() async => null;
}

void main() {
  testWidgets('checks valid usernames after the debounce and reports available',
      (tester) async {
    final service = _HandleOperations(true);
    final controller = TextEditingController();
    final states = <bool>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: HandleAvailabilityField(
          controller: controller,
          service: service,
          onAvailabilityChanged: states.add,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextFormField), 'zap_user');
    expect(service.checks, 0);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(service.checks, 1);
    expect(find.text('Available'), findsOneWidget);
    expect(states, contains(true));
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('shows taken state and keeps the handle unavailable',
      (tester) async {
    final service = _HandleOperations(false);
    final controller = TextEditingController();
    var available = true;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: HandleAvailabilityField(
          controller: controller,
          service: service,
          onAvailabilityChanged: (value) => available = value,
        ),
      ),
    ));

    await tester.enterText(find.byType(TextFormField), 'taken_name');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('That handle is taken'), findsOneWidget);
    expect(available, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
