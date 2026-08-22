import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

void main() {
  testWidgets('Zap component barrel renders representative widgets',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultTabController(
          length: 2,
          child: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const AppAppBar(titleText: 'Components'),
                  const AppTabBar(tabs: ['All', 'Sent']),
                  AppCard(
                    child: Column(
                      children: [
                        AppButton(label: 'Action', onTap: () {}),
                        const AppSearchBar(hint: 'Find files'),
                        const AppTextField(
                          label: 'Email',
                          hint: 'you@example.com',
                        ),
                        const Wrap(
                          spacing: 8,
                          children: [
                            AppChip(label: 'Nearby', isSelected: true),
                            AppChip(label: 'History'),
                          ],
                        ),
                        const AppStatusChip(status: AppStatus.success),
                        const AppStatusChip(status: AppStatus.warning),
                        const AppStatusBadge(
                          status: AppStatus.pending,
                          label: 'Pending',
                        ),
                        const AppProgressBar(value: 0.4),
                        const AppProgressRing(
                          value: 0.4,
                          child: Text('40'),
                        ),
                      ],
                    ),
                  ),
                  const AppDeviceTile(name: 'Pixel', os: 'Android'),
                  const AppFriendTile(name: 'Ava', subtitle: 'Online'),
                  AppTransferTile(
                    fileName: 'report.pdf',
                    sizeLabel: '42 KB',
                    peerName: 'Ava',
                    timestamp: DateTime(2026),
                  ),
                  const AppFileTile(name: 'photo.jpg', sizeLabel: '2 MB'),
                  const AppFileGlyph(mimeType: 'image/png'),
                  const AppColorSwatch(color: Colors.blue, selected: true),
                  const AppWaveform(progress: 0.5),
                  const AppLoadingSkeleton(height: 24),
                  const AppQRDisplay(data: 'zap-test', size: 120),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Components'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Nearby'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Pixel'), findsOneWidget);
    expect(find.text('Ava'), findsWidgets);
    expect(find.text('report.pdf'), findsOneWidget);
  });

  testWidgets('AppNavBar exposes the four planned shell tabs', (tester) async {
    var selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              bottomNavigationBar: AppNavBar(
                currentIndex: selectedIndex,
                friendRequestCount: 2,
                unseenTransferCount: 3,
                onTap: (index) => setState(() => selectedIndex = index),
              ),
            );
          },
        ),
      ),
    );

    expect(find.byIcon(LucideIcons.house), findsOneWidget);
    expect(find.byIcon(LucideIcons.users), findsOneWidget);
    expect(find.byIcon(LucideIcons.rotate_ccw_clock), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.users));
    await tester.pumpAndSettle();

    expect(selectedIndex, 1);
    expect(find.text('Friends'), findsOneWidget);
  });

  testWidgets('AppScaffold lays out scrollable body content', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppScaffold(
          ambient: AmbientMode.none,
          padding: EdgeInsets.zero,
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 120,
                  child: Text('Visible home content'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final content = find.text('Visible home content');
    expect(content, findsOneWidget);
    expect(tester.getSize(content).height, greaterThan(0));
  });
}
