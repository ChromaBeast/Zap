import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_notice.dart';

void main() {
  testWidgets('says how many transfers run and to keep the app open',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: ActiveTransfersNotice(count: 2))));
    expect(find.text('2 transfers in progress'), findsOneWidget);
    expect(find.text('Keep Zap open until this finishes'), findsOneWidget);
  });
}
