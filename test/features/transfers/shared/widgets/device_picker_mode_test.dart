import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_empty_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_selector.dart';

void main() {
  testWidgets('mode selector fits narrow screens with enlarged text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
      child: Scaffold(
          body: Padding(
              padding: const EdgeInsets.all(16),
              child: TransferModeSelector(
                  mode: TransferSendMode.local,
                  onChanged: (_) {},
                  onRetryDiscovery: () {}))),
    )));
    expect(tester.takeException(), isNull);
    expect(find.text('Remote'), findsOneWidget);
  });
  testWidgets(
      'mode changes update explanation and recipient retains long names',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var mode = TransferSendMode.auto;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: StatefulBuilder(
      builder: (context, setState) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TransferModeSelector(
              mode: mode, onChanged: (value) => setState(() => mode = value)),
          CircularTargetCard(
              target: PickerTarget(
            name: 'Family Windows laptop in the living room',
            type: 'laptop',
            connectionLabel: 'Same Wi-Fi · Check connection',
            onTap: () {},
          )),
        ]),
      ),
    ))));
    await tester.tap(find.text('Local'));
    await tester.pumpAndSettle();
    expect(mode, TransferSendMode.local);
    expect(find.text(TransferSendMode.local.description), findsOneWidget);
    expect(
        find.text('Family Windows laptop in the living room'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recipient row supports Enter and Space activation',
      (tester) async {
    var sends = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: CircularTargetCard(
          target: PickerTarget(
              name: 'Laptop', type: 'laptop', onTap: () => sends++)),
    )));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(sends, 2);
  });

  testWidgets('Local empty state offers explicit Remote switch at large text',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var switches = 0;
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
      child: Scaffold(
          body: SingleChildScrollView(
              child: Padding(
        padding: const EdgeInsets.all(16),
        child: DevicePickerEmptyCard(
            mode: TransferSendMode.local, onUseRemote: () => switches++),
      ))),
    )));
    await tester.tap(find.text('Use Remote'));
    expect(switches, 1);
    expect(tester.takeException(), isNull);
  });
}
