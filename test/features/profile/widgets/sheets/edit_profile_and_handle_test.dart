import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/widgets/sheets/edit_profile_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/handle_change_dialog.dart';
import 'package:zap/shared/state/zap.dart';

import '../../profile_test_support.dart';

void main() {
  late ProfileAuth auth;
  late ProfileHandles handles;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    auth = ProfileAuth();
    handles = ProfileHandles();
    Zap.put<AuthService>(auth);
  });
  tearDown(() => Zap.reset());

  Future<void> openEdit(WidgetTester tester, {String? photo}) async {
    await mountProfile(
        tester,
        Builder(
            builder: (context) => TextButton(
                  onPressed: () =>
                      EditProfileSheet.show(context, 'Current name', photo),
                  child: const Text('Edit'),
                )));
    await tapProfile(tester, 'Edit');
  }

  testWidgets(
      'profile restores avatar and saves trimmed name with selected image/color',
      (tester) async {
    await openEdit(tester, photo: 'assets/avatars/avatar_cat.png?bg=green');
    expect(find.text('Current name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  New name  ');
    final rocket = find.byWidgetPredicate((w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName ==
            'assets/avatars/avatar_rocket.webp');
    await tester.ensureVisible(rocket);
    await tester.tap(rocket);
    final blue = find.byWidgetPredicate((w) =>
        w is Container &&
        w.constraints?.maxWidth == 40 &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == AppTokens.signalBlue);
    await tester.tap(blue);
    await tapProfile(tester, 'Save changes');
    expect(auth.updates.single,
        ('New name', 'assets/avatars/avatar_rocket.png?bg=blue'));
    expect(find.byType(EditProfileSheet), findsNothing);
  });

  testWidgets('blank names never save; failed updates retain editable draft',
      (tester) async {
    await openEdit(tester);
    await tester.enterText(find.byType(TextField), '  ');
    await tapProfile(tester, 'Save changes');
    expect(auth.updates, isEmpty);
    expect(find.byType(EditProfileSheet), findsOneWidget);
    auth.fail = true;
    await tester.enterText(find.byType(TextField), 'Draft');
    await tapProfile(tester, 'Save changes');
    expect(auth.updates.single.$1, 'Draft');
    expect(find.byType(EditProfileSheet), findsOneWidget);
    final save = tester.widget<AppButton>(find
        .byWidgetPredicate((w) => w is AppButton && w.label == 'Save changes'));
    expect(save.isLoading, isFalse);
    auth.fail = false;
    await tapProfile(tester, 'Save changes');
    expect(auth.updates, hasLength(2));
    expect(find.byType(EditProfileSheet), findsNothing);
  });

  for (final failure in [false, true]) {
    testWidgets(
        'username claim returns result or restores editing on failure=$failure',
        (tester) async {
      String? result;
      handles.fail = failure;
      await mountProfile(
          tester,
          Builder(
              builder: (context) => TextButton(
                    onPressed: () async => result =
                        await HandleChangeDialog.show(context,
                            service: handles),
                    child: const Text('Change'),
                  )));
      await tapProfile(tester, 'Change');
      final saveFinder =
          find.byWidgetPredicate((w) => w is AppButton && w.label == 'Save');
      expect(tester.widget<AppButton>(saveFinder).onTap, isNull);
      await tester.enterText(find.byType(TextFormField), 'new_handle');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(tester.widget<AppButton>(saveFinder).onTap, isNotNull);
      await tapProfile(tester, 'Save');
      expect(handles.claims, ['new_handle']);
      if (failure) {
        expect(result, isNull);
        expect(find.byType(HandleChangeDialog), findsOneWidget);
        expect(tester.widget<AppButton>(saveFinder).isLoading, isFalse);
        expect(tester.widget<AppButton>(saveFinder).onTap, isNull);
        await tapProfile(tester, 'Cancel');
      } else {
        expect(result, 'new_handle');
        expect(find.byType(HandleChangeDialog), findsNothing);
      }
    });
  }
}
