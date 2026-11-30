import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/theme/app_directional_icons.dart';
import 'package:zap/core/widgets/app_avatar.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_dropdown.dart';
import 'package:zap/core/widgets/app_page_header.dart';
import 'package:zap/core/widgets/app_text_field.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  testWidgets(
      'loading blocks duplicate actions and success/error preserve button state',
      (tester) async {
    var taps = 0;
    Future<void> pump(
            {bool loading = false, ButtonState state = ButtonState.idle}) =>
        tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: AppButton(
          label: 'Send',
          onTap: () => taps++,
          loading: loading,
          state: state,
        ))));
    await pump(loading: true);
    await tester.tap(find.byType(AppButton));
    await tester.pump(const Duration(milliseconds: 500));
    expect(taps, 0);
    expect(find.byKey(const ValueKey('loading')), findsOneWidget);
    await pump(state: ButtonState.success);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('success-pulse')), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    expect(taps, 1);
    await pump(state: ButtonState.error);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byType(AppButton));
    expect(taps, 2);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('dropdown selection returns chosen destination', (tester) async {
    String? choice;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: AppDropdown<String>(
      label: 'Destination',
      hint: 'Choose device',
      onChanged: (value) => choice = value,
      items: const [
        DropdownMenuItem(value: 'phone', child: Text('Phone')),
        DropdownMenuItem(value: 'laptop', child: Text('Laptop'))
      ],
    ))));
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Laptop').last);
    await tester.pumpAndSettle();
    expect(choice, 'laptop');
    expect(find.text('Destination'), findsOneWidget);
  });

  testWidgets(
      'password visibility, focus replacement, submission and disable work',
      (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    final controller = TextEditingController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(controller.dispose);
    String? submitted;
    Future<void> pump(FocusNode focus, {bool enabled = true}) =>
        tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: AppTextField(
          label: 'Password',
          obscure: true,
          controller: controller,
          focusNode: focus,
          enabled: enabled,
          errorText: enabled ? null : 'Try again',
          onFieldSubmitted: (value) => submitted = value,
        ))));
    await pump(first);
    await tester.enterText(find.byType(TextFormField), 'secret');
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isFalse);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    expect(submitted, 'secret');
    await pump(second);
    second.requestFocus();
    await tester.pump();
    expect(second.hasFocus, isTrue);
    expect(first.hasFocus, isFalse);
    await pump(second, enabled: false);
    expect(find.text('Try again'), findsOneWidget);
    expect(
        tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('header exposes custom actions and returns via implied back',
      (tester) async {
    var actions = 0;
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () =>
                          Navigator.of(context).push(MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                                body: AppPageHeader(
                                    title: 'Details',
                                    subtitle: 'File metadata',
                                    implyLeading: true,
                                    bottom: const Text('Filters'),
                                    actions: [
                                  AppPageHeaderButton(
                                      icon: Icons.copy,
                                      onPressed: () => actions++),
                                  AppPageHeaderButton(
                                      icon: Icons.share,
                                      onPressed: () => actions++),
                                ])),
                          )),
                      child: const Text('Open')),
                ))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Filters'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.copy));
    await tester.tap(find.byIcon(Icons.share));
    expect(actions, 2);
    await tester.tap(find.byIcon(AppDirectionalIcons.arrowLeft));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
  });

  testWidgets(
      'avatar assets honor color choices and missing assets show fallback',
      (tester) async {
    for (final background in [
      'purple',
      'blue',
      'green',
      'amber',
      'rose',
      'dark',
      'other'
    ]) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: AppAvatar(
        imageUrl: 'assets/icons/zap_logo_mark_transparent.png?bg=$background',
        statusColor: Colors.green,
      ))));
      expect(find.byType(Image), findsOneWidget);
      expect(find.byType(Stack), findsWidgets);
    }
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: AppAvatar(
      imageUrl: 'assets/missing.png',
      fallbackIcon: Icons.computer,
    ))));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.computer), findsOneWidget);
  });

  for (final show in [
    AppToast.error,
    AppToast.loading,
    AppToast.success,
    AppToast.info
  ]) {
    testWidgets('toast $show renders detail and dismisses after its duration',
        (tester) async {
      await Zap.reset();
      Zap.testMode = false;
      addTearDown(() async {
        Zap.testMode = true;
        await Zap.reset();
      });
      await tester.pumpWidget(MaterialApp(
          navigatorKey: appRootNavigatorKey,
          home: const Scaffold(body: Text('Host'))));
      show('Message', detail: 'Try again');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text('Message'), findsNothing);
    });
  }
}
