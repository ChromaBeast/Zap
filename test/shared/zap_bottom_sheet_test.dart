import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  testWidgets('bottom sheet surface follows its content height',
      (tester) async {
    await Zap.reset();
    addTearDown(Zap.reset);
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      navigatorKey: appRootNavigatorKey,
      home: const Scaffold(body: SizedBox()),
    ));
    Zap.bottomSheet(const SizedBox(height: 240, child: Text('Sheet content')));
    await tester.pumpAndSettle();

    final sheet = tester.getRect(find.byType(BottomSheet));
    expect(sheet.height, 240);
    expect(sheet.bottom, 800);
    expect(tester.takeException(), isNull);
    appRootNavigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
  });
}
