import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_empty_card.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);

  Future<void> pumpCard(WidgetTester tester, TransferSendMode mode) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: Scaffold(body: DevicePickerEmptyCard(mode: mode)),
    ));
  }

  testWidgets('Nearby empty state explains sharing over a hotspot',
      (tester) async {
    await pumpCard(tester, TransferSendMode.local);
    await tester.tap(find.text('No Wi-Fi? Use a hotspot'));
    await tester.pumpAndSettle();

    expect(find.text('Share without Wi-Fi'), findsOneWidget);
    expect(find.textContaining('turn on its mobile hotspot'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(find.text('Share without Wi-Fi'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Internet empty state has no hotspot help', (tester) async {
    await pumpCard(tester, TransferSendMode.remote);
    expect(find.text('No Wi-Fi? Use a hotspot'), findsNothing);
    expect(find.text('No one to send to yet'), findsOneWidget);
  });
}
