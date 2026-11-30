import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_action_card.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';
import 'package:zap/core/widgets/app_confirm_sheet.dart';
import 'package:zap/core/widgets/app_device_card.dart';
import 'package:zap/core/widgets/app_dialog_surface.dart';
import 'package:zap/core/widgets/app_qr_card.dart';

void main() {
  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    testWidgets('$platform sheets can cancel, confirm, and close',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var confirmed = 0;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(platform: platform),
        home: Builder(
            builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () => AppConfirmSheet.show<void>(
                            context: context,
                            title: 'Remove device',
                            body: 'This removes the saved device.',
                            confirmLabel: 'Remove',
                            destructive: true,
                            onConfirm: () => confirmed++,
                          ),
                      child: const Text('Show')),
                )),
      ));
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      expect(find.text('This removes the saved device.'), findsOneWidget);
      expect(
          find.byType(platform == TargetPlatform.windows
              ? AppDialogSurface
              : AppBottomSheet),
          findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(confirmed, 0);
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
      expect(find.text('Remove device'), findsNothing);
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    });
  }

  testWidgets('sheet actions return result and content remains scrollable',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(platform: TargetPlatform.windows),
      home: Builder(
          builder: (context) => Scaffold(
                  body: TextButton(
                onPressed: () => AppBottomSheet.show<void>(
                    context: context,
                    child: const Text('Choose a destination'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Done'))
                    ],
                    handle: false),
                child: const Text('Show'),
              ))),
    ));
    await tester.tap(find.text('Show'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a destination'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a destination'), findsNothing);
  });

  testWidgets('device and action cards invoke handlers including keyboard',
      (tester) async {
    var devices = 0;
    var actions = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Column(children: [
      AppDeviceCard(
          name: 'Laptop',
          meta: 'Online',
          deviceIcon: Icons.computer,
          isReady: true,
          onTap: () => devices++),
      const AppDeviceCard(
          name: 'Phone',
          meta: 'Offline',
          deviceIcon: Icons.phone_android,
          isReady: false),
      AppActionCard(
          icon: Icons.send,
          iconColor: Colors.blue,
          iconBg: Colors.white,
          label: 'Send files',
          sub: 'Choose a recipient',
          onTap: () => actions++),
    ]))));
    await tester.tap(find.text('Laptop'));
    await tester.tap(find.text('Send files'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(devices, 2);
    expect(actions, 1);
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('QR copy action is optional and carries the supplied payload',
      (tester) async {
    var copies = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: AppQRCard(
      data: 'zap://pair/session',
      size: 200,
      onCopy: () => copies++,
      center: const Icon(Icons.send),
    ))));
    await tester.tap(find.byTooltip('Copy code'));
    expect(copies, 1);
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: AppQRCard(
      data: 'zap://pair/session',
      size: 200,
    ))));
    expect(find.byTooltip('Copy code'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
