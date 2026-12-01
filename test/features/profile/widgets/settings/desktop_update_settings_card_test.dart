import 'dart:io';
import 'dart:ui' as ui;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/profile/widgets/settings/desktop_update_settings_card.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';
import '../../../../shared/services/system/app_update/desktop_update_test_support.dart';

void main() {
  setUp(() {
    AppCopy.language = 'en';
  });
  for (final width in [360.0, 1100.0]) {
    testWidgets('update settings work at width $width', (tester) async {
      const screenshots = String.fromEnvironment('UPDATE_SCREENSHOT_DIR');
      if (screenshots.isNotEmpty) {
        await (FontLoader('GoogleSans')
              ..addFont(rootBundle.load('assets/fonts/subset/GoogleSans-Regular.ttf')))
            .load();
        await (FontLoader('MaterialIcons')
              ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
            .load();
      }
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final backend = FakeDesktopUpdateBackend();
      DesktopUpdateMode? saved;
      final service = updateService(backend, saveMode: (value) async {
        saved = value;
      });
      addTearDown(service.onClose);
      final boundary = GlobalKey();
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(useMaterial3: true, fontFamily: 'GoogleSans'),
        home: RepaintBoundary(
            key: boundary,
            child: Scaffold(
              body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: DesktopUpdateSettingsCard(service: service)),
            )),
      ));
      expect(find.text('APP UPDATES'), findsOneWidget);
      await tester.tap(find.text('Check for updates'));
      await tester.pumpAndSettle();
      expect(find.text('Version 1.1.0+2 is available.'), findsOneWidget);
      expect(backend.downloads, 0);
      await tester.tap(find.byType(DropdownButtonFormField<DesktopUpdateMode>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manual checks only').last);
      await tester.pumpAndSettle();
      expect(saved, DesktopUpdateMode.manual);
      expect(tester.takeException(), isNull);
      if (screenshots.isNotEmpty) {
        await tester.runAsync(() async {
          final image = await (boundary.currentContext!.findRenderObject()
                  as RenderRepaintBoundary)
              .toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await Directory(screenshots).create(recursive: true);
          await File('$screenshots/updates-${width.toInt()}.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }
      await tester.tap(find.text('Install and restart'));
      await tester.pumpAndSettle();
      expect(backend.installs, 1);
    });
  }
  testWidgets('Hindi update controls fit a narrow window', (tester) async {
    AppCopy.language = 'hi';
    addTearDown(() {
      AppCopy.language = 'en';
    });
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = updateService(FakeDesktopUpdateBackend());
    addTearDown(service.onClose);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: SingleChildScrollView(
                child: DesktopUpdateSettingsCard(service: service)))));
    expect(find.text('ऐप अपडेट'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
