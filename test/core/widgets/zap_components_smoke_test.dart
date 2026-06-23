import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
                  const ZapAppBar(titleText: 'Components'),
                  const ZapTabBar(tabs: ['All', 'Sent']),
                  ZapCard(
                    child: Column(
                      children: [
                        ZapButton(label: 'Action', onTap: () {}),
                        const ZapSearchBar(hint: 'Find files'),
                        const ZapTextField(
                          label: 'Email',
                          hint: 'you@example.com',
                        ),
                        const Wrap(
                          spacing: 8,
                          children: [
                            ZapChip(label: 'Nearby', isSelected: true),
                            ZapChip(label: 'History'),
                          ],
                        ),
                        const ZapStatusChip(status: ZapStatus.success),
                        const ZapStatusChip(status: ZapStatus.warning),
                        const ZapStatusBadge(
                          status: ZapStatus.pending,
                          label: 'Pending',
                        ),
                        const ZapProgressBar(value: 0.4),
                        const ZapProgressRing(
                          value: 0.4,
                          child: Text('40'),
                        ),
                      ],
                    ),
                  ),
                  const ZapDeviceTile(name: 'Pixel', os: 'Android'),
                  const ZapFriendTile(name: 'Ava', subtitle: 'Online'),
                  ZapTransferTile(
                    fileName: 'report.pdf',
                    sizeLabel: '42 KB',
                    peerName: 'Ava',
                    timestamp: DateTime(2026),
                  ),
                  const ZapFileTile(name: 'photo.jpg', sizeLabel: '2 MB'),
                  const ZapFileGlyph(mimeType: 'image/png'),
                  const ZapRadarPulse(active: false),
                  const ZapColorSwatch(color: Colors.blue, selected: true),
                  const ZapWaveform(progress: 0.5),
                  const ZapLoadingSkeleton(height: 24),
                  const ZapQRDisplay(data: 'zap-test', size: 120),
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

  testWidgets('ZapNavBar exposes the four planned shell tabs', (tester) async {
    var selectedIndex = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              bottomNavigationBar: ZapNavBar(
                currentIndex: selectedIndex,
                nearbyBadgeCount: 1,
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
    expect(find.byIcon(LucideIcons.radar), findsOneWidget);
    expect(find.byIcon(LucideIcons.users), findsOneWidget);
    expect(find.byIcon(LucideIcons.history), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.users));
    await tester.pumpAndSettle();

    expect(selectedIndex, 2);
    expect(find.text('Friends'), findsOneWidget);
  });

  testWidgets('ZapScaffold lays out scrollable body content', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ZapScaffold(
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
