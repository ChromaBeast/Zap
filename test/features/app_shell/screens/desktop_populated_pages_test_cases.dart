part of 'main_screen_rendering_test.dart';

void desktopPopulatedPageTests() {
  for (var tab = 0; tab < 4; tab++) {
    testWidgets('populated desktop page $tab resizes with long names',
        (tester) async {
      await tester.runAsync(() => setupFakes());
      final friend = Friend(
        id: 'friend',
        userId: 'me',
        friendUserId: 'other',
        friendEmail: 'a.long.email.address@example.com',
        friendDisplayName: 'A friend with a very long display name',
        addedAt: DateTime(2026),
        isOnline: true,
      );
      Zap.find<FriendsService>().friends.add(friend);
      Zap.find<FriendsFeatureState>().friends.add(friend);
      Zap.find<DeviceService>().myDevices.add(DeviceModel(
            id: 'another-device',
            name: 'A desktop computer with a very long name',
            os: 'windows',
            lastSeen: DateTime.now(),
            isOnline: true,
          ));
      final workflow = Zap.find<RemoteShareWorkflow>();
      workflow.selectedFiles.add(ShareableFile(
        name: '${'long_filename_' * 8}.apk',
        size: 75066301,
        path: '/example/test.apk',
      ));
      final remote = workflow as FakeRemoteShareWorkflow;
      remote.activeRemoteTransfers.add(ActiveTransfer(
        id: 'active',
        fileName: 'An APK with a very long file name.apk',
        status: 'Transferring',
        progress: .42,
        isDownload: false,
      ));
      await Zap.delete<HistoryFeatureState>();
      final history = Zap.put<HistoryFeatureState>(_LayoutHistoryState());
      history.history.add(TransferHistoryTableData(
        id: 'history',
        fileName: '${'long_filename_' * 8}.apk',
        fileSize: 75066301,
        timestamp: DateTime(2026),
        userOrDeviceName: friend.friendDisplayName,
        isSender: true,
        status: 'completed',
      ));
      Zap.find<MainShellState>().changeIndex(tab.clamp(0, 2));
      if (tab == 3) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(700, 520);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(wrapWithRiverpod(const FileSelectionScreen()));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.drag(find.byType(NestedScrollView), const Offset(0, -500));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.getSize(find.byType(ReorderableListView)).height,
            greaterThanOrEqualTo(64),
            reason: 'Selected files must remain usable in a short window');
        final filename = workflow.selectedFiles.single.name;
        await tester.ensureVisible(find.text(filename));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text(filename).hitTestable(), findsOneWidget);
      }
      await checkResponsiveScreen(tester,
          page: tab == 3 ? const FileSelectionScreen() : const MainScreen(),
          wrap: wrapWithRiverpod);
    });
  }

  testWidgets('main shell selection follows tab clicks and badge updates',
      (tester) async {
    await tester.runAsync(() => setupFakes());
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrapWithRiverpod(const MainScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Friends').first);
    await tester.pumpAndSettle();
    expect(find.byType(FriendsScreen), findsOneWidget);
    expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        1);
    final shell = Zap.find<MainShellState>();
    shell.navBadges.value = const NavBadgeState(friendsRequests: 3);
    await tester.pumpAndSettle();
    expect(find.text('3'), findsWidgets);
    await tester.tap(find.text('History').first);
    await tester.pumpAndSettle();
    expect(find.byType(HistoryScreen), findsOneWidget);
    expect(
        tester
            .widget<NavigationRail>(find.byType(NavigationRail))
            .selectedIndex,
        2);
    expect(tester.takeException(), isNull);
  });
}
