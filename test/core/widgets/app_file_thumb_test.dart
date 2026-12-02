import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_file_thumb.dart';

void main() {
  Widget host(Widget child) =>
      MaterialApp(home: Scaffold(body: Center(child: child)));

  testWidgets('shows the type icon when no path is given', (tester) async {
    await tester.pumpWidget(host(const AppFileThumb(fileName: 'a.png')));
    expect(find.byType(Image), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
  });

  testWidgets('keeps the icon for a missing image file', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(host(const AppFileThumb(
        fileName: 'a.png',
        path: '/definitely/not/here/a.png',
      )));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.byType(Icon), findsOneWidget);
  });

  testWidgets('never decodes a non-image path', (tester) async {
    final dir = Directory.systemTemp.createTempSync('thumb');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.pdf')..writeAsBytesSync([1, 2, 3]);
    await tester.runAsync(() async {
      await tester
          .pumpWidget(host(AppFileThumb(fileName: 'a.pdf', path: file.path)));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('decodes small and falls back when the bytes are bad',
      (tester) async {
    final dir = Directory.systemTemp.createTempSync('thumb');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/a.png')..writeAsBytesSync([1, 2, 3]);
    await tester.runAsync(() async {
      await tester.pumpWidget(
          host(AppFileThumb(fileName: 'a.png', path: file.path, size: 44)));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<ResizeImage>());
    expect((image.image as ResizeImage).width, 132);
    // errorBuilder is the fallback; the icon is built for it too.
    expect(image.errorBuilder, isNotNull);
    expect(
        image.errorBuilder!(
            tester.element(find.byType(Image)), 'e', StackTrace.empty),
        isA<Container>());
  });
}
