import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_dialog.dart';
import 'package:unishare_app/shared/widgets/dialogs/transfer_accept_dialog.dart';

void main() {
  Future<void> pumpConstrainedApp(
    WidgetTester tester,
    Widget child,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(child: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'AppDialog keeps wrapped actions visible without overflow',
    (tester) async {
      await pumpConstrainedApp(
        tester,
        AppDialog(
          titleText: 'Incoming Files',
          contentText: List.filled(
            24,
            'This dialog should scroll instead of overflowing on short screens.',
          ).join(' '),
          actions: [
            SizedBox(
              width: 260,
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('Review Later'),
              ),
            ),
            SizedBox(
              width: 260,
              child: FilledButton(
                onPressed: () {},
                child: const Text('Accept Now'),
              ),
            ),
          ],
        ),
      );

      expect(tester.takeException(), isNull);

      final reviewRect = tester.getRect(find.text('Review Later'));
      final acceptRect = tester.getRect(find.text('Accept Now'));
      expect(reviewRect.bottom, lessThanOrEqualTo(640));
      expect(acceptRect.bottom, lessThanOrEqualTo(640));
    },
  );

  testWidgets(
    'TransferAcceptDialog stays scrollable with tall content and visible actions',
    (tester) async {
      await pumpConstrainedApp(
        tester,
        TransferAcceptDialog(
          titleText: 'Incoming Files',
          senderLabel: 'From Someone with a very long device name',
          summaryName: '12 files',
          sizeLabel: '1.24 GB',
          initialDirectory:
              '/storage/emulated/0/Download/UniShare/Very/Long/Folder/Path',
          initialDuplicatePolicy: DuplicateNamePolicy.rename,
          availableBytes: 1024 * 1024 * 1024,
          rememberSenderLabel:
              'Always accept from Someone with a very long display name',
          fileOptions: List.generate(
            8,
            (index) => TransferAcceptFileOption(
              id: 'file-$index',
              name:
                  'Screenshot_20260330_00${index}59_really_long_filename_$index.png',
              size: 256000 + index,
              relativePath: 'Screenshots/Really/Long/Nested/Path/$index',
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Reject'), findsOneWidget);
      expect(find.text('Accept selected'), findsOneWidget);

      final rejectRect = tester.getRect(find.text('Reject'));
      final acceptRect = tester.getRect(find.text('Accept selected'));
      expect(rejectRect.bottom, lessThanOrEqualTo(640));
      expect(acceptRect.bottom, lessThanOrEqualTo(640));
      expect(find.byType(SingleChildScrollView), findsWidgets);
    },
  );
}
