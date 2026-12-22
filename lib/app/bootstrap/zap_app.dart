import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/app/providers/app_router.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/theme/app_system_bars.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/core/widgets/app_scroll_behavior.dart';

class ZapApp extends ConsumerWidget {
  const ZapApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(coreServicesProvider);
    final router = ref.watch(appRouterProvider);
    final theme = ref.watch(themeSettingsProvider);
    final localeService = ref.watch(localeServiceProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([theme, localeService.locale]),
      builder: (context, _) => MaterialApp.router(
        title: AppCopy.text('uife2079dc'),
        debugShowCheckedModeBanner: false,
        scrollBehavior: const AppScrollBehavior(),
        theme: AppTheme.lightTheme,
        darkTheme: theme.activeDarkTheme,
        themeMode: theme.materialThemeMode,
        locale: localeService.locale.value,
        supportedLocales: localeService.supportedLocales,
        // material_ui's delegates also cover the Cupertino and Widgets ones.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        routerConfig: router,
        builder: (context, child) => AppSystemBarsRegion(
          child: AppTextScaleLimiter(
            child: Stack(
              children: [
                if (child != null)
                  // Desktop users expect to select and copy on-screen text.
                  isDesktopTarget ? _SelectableShell(child: child) : child,
                _DeferredStartupBootstrap(ref: ref),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DeferredStartupBootstrap extends StatefulWidget {
  const _DeferredStartupBootstrap({required this.ref});

  final WidgetRef ref;

  @override
  State<_DeferredStartupBootstrap> createState() =>
      _DeferredStartupBootstrapState();
}

class _DeferredStartupBootstrapState extends State<_DeferredStartupBootstrap> {
  bool _didSchedule = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didSchedule) return;
    _didSchedule = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stopwatch = Stopwatch()..start();
      final ref = widget.ref;
      ref
        ..read(firebaseDatabaseProvider)
        ..read(shorebirdServiceProvider)
        ..read(appUpdateServiceProvider);
      stopwatch.stop();
      Zap.log(
        'Startup: deferred core services initialized in '
        '${stopwatch.elapsedMilliseconds}ms',
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// SelectionArea needs an Overlay ancestor, and MaterialApp.builder runs above
/// the Navigator's own Overlay, so it gets one of its own.
class _SelectableShell extends StatefulWidget {
  const _SelectableShell({required this.child});

  final Widget child;

  @override
  State<_SelectableShell> createState() => _SelectableShellState();
}

class _SelectableShellState extends State<_SelectableShell> {
  late final OverlayEntry _entry = OverlayEntry(
    builder: (_) => SelectionArea(child: widget.child),
  );

  @override
  void didUpdateWidget(covariant _SelectableShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The entry's builder reads widget.child; rebuild it when that changes.
    _entry.markNeedsBuild();
  }

  @override
  void dispose() {
    _entry
      ..remove()
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Overlay(initialEntries: [_entry]);
}
