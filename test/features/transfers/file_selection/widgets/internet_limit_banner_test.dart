import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/internet_limit_banner.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_limits.dart';

void main() {
  Future<void> pump(WidgetTester t, List<ShareableFile> files) =>
      t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: InternetLimitBanner(summary: summarizeSelectedFiles(files)),
        ),
      ));

  ShareableFile file(int size) =>
      ShareableFile(name: 'f.bin', size: size, path: '/x/f.bin');

  testWidgets('hidden at exactly the limit', (tester) async {
    await pump(tester, [file(friendInternetSendLimitBytes)]);
    expect(find.textContaining('Over'), findsNothing);
  });

  testWidgets('shown just over the limit, naming the alternative',
      (tester) async {
    await pump(tester, [file(friendInternetSendLimitBytes + 1)]);
    expect(find.text(InternetLimitBanner.message()), findsOneWidget);
    expect(InternetLimitBanner.message(), contains('Wi-Fi or nearby'));
    expect(InternetLimitBanner.message(), contains('2 GB'));
  });

  testWidgets('shown when several files together pass the limit',
      (tester) async {
    await pump(tester, [
      file(friendInternetSendLimitBytes ~/ 2 + 1),
      file(friendInternetSendLimitBytes ~/ 2 + 1),
    ]);
    expect(find.byType(Text), findsOneWidget);
  });
}
