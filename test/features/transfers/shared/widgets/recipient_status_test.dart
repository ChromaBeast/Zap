import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_targets.dart';

void main() {
  group('recipientStatus', () {
    RecipientStatus status(
      PickerTargetKind kind, {
      bool online = true,
      TransferSendMode mode = TransferSendMode.auto,
      bool sameLocalNetwork = false,
    }) =>
        recipientStatus(
          kind: kind,
          online: online,
          mode: mode,
          sameLocalNetwork: sameLocalNetwork,
        );

    test('nearby peers: Wi-Fi with a LAN address, otherwise Nearby', () {
      for (final mode in TransferSendMode.values) {
        expect(
            status(PickerTargetKind.nearby, mode: mode, sameLocalNetwork: true),
            RecipientStatus.onYourWifi);
        expect(status(PickerTargetKind.nearby, mode: mode),
            RecipientStatus.nearby);
      }
    });

    test('own devices', () {
      const device = PickerTargetKind.ownDevice;
      for (final mode in TransferSendMode.values) {
        expect(
            status(device, online: false, mode: mode), RecipientStatus.offline);
      }
      expect(
          status(device, sameLocalNetwork: true), RecipientStatus.onYourWifi);
      expect(
          status(device, sameLocalNetwork: true, mode: TransferSendMode.local),
          RecipientStatus.onYourWifi);
      expect(
          status(device, sameLocalNetwork: true, mode: TransferSendMode.remote),
          RecipientStatus.overInternet);
      expect(status(device, mode: TransferSendMode.local),
          RecipientStatus.notNearby);
      expect(status(device), RecipientStatus.overInternet);
      expect(status(device, mode: TransferSendMode.remote),
          RecipientStatus.overInternet);
    });

    test('friends', () {
      const friend = PickerTargetKind.friend;
      expect(status(friend), RecipientStatus.overInternet);
      expect(status(friend, mode: TransferSendMode.remote),
          RecipientStatus.overInternet);
      expect(status(friend, mode: TransferSendMode.local),
          RecipientStatus.notNearby);
      for (final mode in TransferSendMode.values) {
        expect(
            status(friend, online: false, mode: mode), RecipientStatus.offline);
      }
    });

    test('labels are short and never compound', () {
      expect(RecipientStatus.values.map((s) => s.label), [
        'On your Wi-Fi',
        'Nearby',
        'Over the internet',
        'Not nearby',
        'Offline',
      ]);
      for (final s in RecipientStatus.values) {
        expect(s.label, isNot(contains('·')));
      }
    });
  });

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('recipient rows show one status in $name theme',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final rows = [
        (PickerTargetKind.nearby, true, RecipientStatus.nearby),
        (PickerTargetKind.ownDevice, true, RecipientStatus.onYourWifi),
        (PickerTargetKind.ownDevice, false, RecipientStatus.offline),
        (PickerTargetKind.friend, true, RecipientStatus.overInternet),
        (PickerTargetKind.friend, false, RecipientStatus.notNearby),
      ];
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Column(children: [
            for (final (kind, online, status) in rows)
              CircularTargetCard(
                target: PickerTarget(
                  name: 'Recipient ${status.name}',
                  type: 'phone',
                  kind: kind,
                  isOwnDevice: kind == PickerTargetKind.ownDevice,
                  isOnline: online,
                  initials: 'R',
                  connectionLabel: status.label,
                  onTap: () {},
                ),
              ),
          ]),
        ),
      ));
      for (final (_, _, status) in rows) {
        final text = tester.widget<Text>(find.text(status.label));
        expect(text.maxLines, 1);
        final context = tester.element(find.text(status.label));
        expect(text.style?.color, AppTokens.mutedTextFor(context));
      }
      expect(find.textContaining('·'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
