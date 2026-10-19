part of 'main_screen_rendering_test.dart';

void desktopSecondaryPageTests() {
  testWidgets('all onboarding steps fit a short window with larger text',
      (tester) async {
    tester.view.physicalSize = const Size(700, 520);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
      return MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.5)),
        child: const OnboardingScreen(),
      );
    })));
    await tester.pump(const Duration(milliseconds: 500));
    for (var step = 0; step < 4; step++) {
      expect(tester.takeException(), isNull, reason: 'Onboarding step $step');
      if (step < 3) {
        await tester.drag(find.byType(PageView), const Offset(-700, 0));
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 500));
      }
    }
    expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 3);
  });

  for (final page in <Widget>[
    const AccountDataScreen(),
    PrivacyPolicyScreen(repository: _OfflinePolicy()),
    const SetupChecklistScreen(),
    const OnboardingScreen(),
    const AuthUpdateGateScreen(
        state: AuthUpdateGateState(
      isBlockingUpdate: true,
      isChecking: false,
      currentVersionLabel: '1.0.51',
      title: 'Update available',
      message: 'Install the latest version to continue sharing files.',
      primaryActionLabel: 'Download update',
      canDismiss: false,
    )),
  ]) {
    testWidgets('${page.runtimeType} adapts to desktop windows and text',
        (tester) async {
      await tester.runAsync(() => setupFakes());
      Zap.put<UserDataExportService>(UserDataExportService());
      await Zap.delete<PermissionService>();
      Zap.put<PermissionService>(_DesktopPermissions());
      await checkResponsiveScreen(tester, page: page, wrap: wrapWithRiverpod);
    });
  }

  for (final page in [const FileDetailsScreen(), const FilePreviewScreen()]) {
    testWidgets('${page.runtimeType} fits long file details on desktop',
        (tester) async {
      await tester.runAsync(() => setupFakes());
      await Zap.delete<HistoryFeatureState>();
      Zap.put<HistoryFeatureState>(_LayoutHistoryState());
      final item = TransferHistoryTableData(
        id: 'desktop-fixture',
        fileName: '${'long_filename_' * 8}.apk',
        fileSize: 75066301,
        filePath: '/missing/${'long_folder/' * 12}file.apk',
        timestamp: DateTime(2026, 10, 20),
        isSender: true,
        userOrDeviceName: 'A desktop device with a long name',
        status: 'completed',
      );
      final router = GoRouter(navigatorKey: appRootNavigatorKey, routes: [
        GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
        GoRoute(path: '/file', builder: (_, __) => page),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await Zap.toNamed('/file', arguments: item);
      await tester.pump();
      // Preserve route arguments while the real page is resized by the helper.
      await checkResponsiveScreen(tester, page: page, wrap: wrapWithRiverpod);
    });
  }
}

class _LayoutHistoryState extends HistoryFeatureState {
  @override
  void onInit() {}
  @override
  void onClose() {}
}

class _OfflinePolicy extends Fake implements PrivacyPolicyRepository {
  @override
  String getLocalMarkdown() => PrivacyPolicyFallback.markdown;
  @override
  Future<String> fetchLatestMarkdown(
          {Duration timeout = const Duration(seconds: 5),
          bool force = false}) async =>
      getLocalMarkdown();
}

class _DesktopPermissions extends Fake
    with ListenableFake
    implements PermissionService {
  @override
  Future<NotificationPermissionState> getNotificationPermissionState() async =>
      NotificationPermissionState.notRequired;
  @override
  Future<bool> isStoragePermissionGranted() async => true;
  @override
  Future<bool> isCameraPermissionGranted() async => false;
}
