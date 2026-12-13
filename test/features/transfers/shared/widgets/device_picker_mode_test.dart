import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_empty_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_targets.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_selector.dart';
import 'package:zap/shared/models/device_model.dart';

void main() {
  testWidgets('availability uses icon colour and one short status',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.darkTheme,
      home: Scaffold(
        body: Column(children: [
          for (final online in [true, false])
            CircularTargetCard(
              target: PickerTarget(
                name: online ? 'Online laptop' : 'Sleeping phone',
                type: online ? 'laptop' : 'phone',
                kind: PickerTargetKind.ownDevice,
                isOwnDevice: true,
                isOnline: online,
                connectionLabel: online ? 'Over the internet' : 'Offline',
                onTap: () {},
              ),
            ),
        ]),
      ),
    ));
    // The status replaces the role; no "My device ·" prefix.
    expect(find.textContaining('My device'), findsNothing);
    expect(find.textContaining('Available'), findsNothing);
    expect(find.text('Offline'), findsOneWidget);
    expect(find.text('Over the internet'), findsOneWidget);
    expect(
        find.byWidgetPredicate((w) =>
            w is Semantics &&
            w.properties.label == 'Online laptop, Over the internet'),
        findsOneWidget);
    final laptop = tester.widget<Icon>(find.byIcon(LucideIcons.laptop));
    final phone = tester.widget<Icon>(find.byIcon(LucideIcons.smartphone));
    expect(laptop.color, AppColorSchemes.dark.onPrimaryContainer);
    expect(phone.color, AppColorSchemes.dark.onSurfaceVariant);
    // Only the online row gets the outlined Send pill.
    expect(find.text('Send'), findsOneWidget);
    // Status is shown once: the dot belongs to the avatar/tile, not the text.
    expect(
        find.byWidgetPredicate((w) =>
            w is Container &&
            w.constraints?.maxWidth == 6 &&
            w.constraints?.maxHeight == 6),
        findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('devices show device icons while friends retain avatars',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Column(children: [
          for (final kind in [
            PickerTargetKind.ownDevice,
            PickerTargetKind.nearby
          ])
            CircularTargetCard(
              target: PickerTarget(
                name: kind.name,
                type: kind == PickerTargetKind.ownDevice ? 'laptop' : 'phone',
                kind: kind,
                initials: 'Me',
                onTap: () {},
              ),
            ),
          CircularTargetCard(
            target: PickerTarget(
              name: 'Friend',
              type: 'phone',
              kind: PickerTargetKind.friend,
              initials: 'F',
              onTap: () {},
            ),
          ),
        ]),
      ),
    ));
    expect(find.byIcon(LucideIcons.laptop), findsOneWidget);
    expect(find.byIcon(LucideIcons.smartphone), findsOneWidget);
    expect(find.byType(AppAvatar), findsOneWidget);
    expect(find.text('Me'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('shared target factories classify desktop and phone operating systems',
      () {
    for (final os in ['Windows', 'macOS', 'Linux', 'Android', 'iOS']) {
      final target = DevicePickerTargets.device(
        DeviceModel(
          id: os,
          name: os,
          os: os,
          lastSeen: DateTime.now(),
          isOnline: true,
        ),
        mode: TransferSendMode.remote,
        sameLocalNetwork: false,
        onTap: () {},
      );
      expect(target.type, ['Android', 'iOS'].contains(os) ? 'phone' : 'laptop');
      expect(target.imageUrl, isNull);
      expect(target.initials, isNull);
    }
  });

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
    expect(find.text('Internet'), findsOneWidget);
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
            connectionLabel: 'On your Wi-Fi',
            onTap: () {},
          )),
        ]),
      ),
    ))));
    // Auto starts collapsed to one line; Change reveals the switch.
    expect(find.text('Nearby'), findsNothing);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
    expect(mode, TransferSendMode.local);
    expect(
        find.textContaining(TransferSendMode.local.description), findsWidgets);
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

  testWidgets(
      'Nearby empty state offers explicit internet switch at large text',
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
    await tester.tap(find.text('Use internet instead'));
    expect(switches, 1);
    expect(tester.takeException(), isNull);
  });
}
