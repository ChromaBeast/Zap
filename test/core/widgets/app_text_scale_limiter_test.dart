import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_text_scale_limiter.dart';

void main() {
  testWidgets('AppTextScaleLimiter clamps textScaler above 2.0',
      (WidgetTester tester) async {
    late double observedScaleFactor;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(3.0)),
        child: MaterialApp(
          home: AppTextScaleLimiter(
            child: Builder(
              builder: (context) {
                observedScaleFactor =
                    MediaQuery.textScalerOf(context).scale(1.0);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );

    expect(observedScaleFactor, 2.0);
  });
}
