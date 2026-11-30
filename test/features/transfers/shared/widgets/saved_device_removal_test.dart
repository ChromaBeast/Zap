import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/saved_device_removal.dart';
import 'package:zap/shared/models/device_model.dart';

void main() {
  Future<void> showCard(
    WidgetTester tester, {
    bool ownDevice = true,
    bool online = false,
    bool removalSucceeds = true,
    required VoidCallback onSend,
    required VoidCallback onRemove,
  }) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
            builder: (context) => CircularTargetCard(
                  target: PickerTarget(
                    name: 'Pixel 9',
                    type: 'phone',
                    isOwnDevice: ownDevice,
                    isOnline: online,
                    onTap: onSend,
                    onRemoveTap: () => confirmSavedDeviceRemoval(
                      context,
                      device: DeviceModel(
                        id: 'old-build-id',
                        name: 'Pixel 9',
                        os: 'android',
                        lastSeen: DateTime(2026, 9, 1),
                        isOnline: false,
                      ),
                      remove: () async {
                        onRemove();
                        return removalSucceeds;
                      },
                    ),
                  ),
                )),
      ),
    ));
  }

  testWidgets('removing an offline saved device requires confirmation',
      (tester) async {
    var sends = 0;
    var removals = 0;
    await showCard(tester, onSend: () => sends++, onRemove: () => removals++);
    await tester.tap(find.byTooltip('Manage saved device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove saved device'));
    await tester.pumpAndSettle();
    expect(sends, 0);
    expect(removals, 0);
    expect(find.textContaining('Last active:'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(removals, 0);

    await tester.tap(find.byTooltip('Manage saved device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove saved device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(removals, 1);
    expect(sends, 0);
    expect(find.text('Saved device removed'), findsOneWidget);
  });

  testWidgets('failed removal shows an error without claiming success',
      (tester) async {
    await showCard(tester,
        removalSucceeds: false, onSend: () {}, onRemove: () {});
    await tester.tap(find.byTooltip('Manage saved device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove saved device'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Could not remove device. Please try again.'),
        findsOneWidget);
    expect(find.text('Saved device removed'), findsNothing);
  });

  for (final online in [true, false]) {
    testWidgets('friends have no removal action when online=$online',
        (tester) async {
      await showCard(tester,
          ownDevice: false, online: online, onSend: () {}, onRemove: () {});
      expect(find.byTooltip('Manage saved device'), findsNothing);
    });
  }

  testWidgets('online own device keeps normal send activation', (tester) async {
    var sends = 0;
    await showCard(tester,
        online: true, onSend: () => sends++, onRemove: () {});
    expect(find.byTooltip('Manage saved device'), findsNothing);
    await tester.tap(find.text('Pixel 9'));
    expect(sends, 1);
  });
}
