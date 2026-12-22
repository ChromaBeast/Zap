part of 'zap.dart';

class AppTestMaterialApp extends MaterialApp {
  const AppTestMaterialApp({
    super.key,
    super.home,
    super.title,
    super.theme,
    super.darkTheme,
    super.themeMode,
    super.locale,
    super.supportedLocales,
    super.localizationsDelegates,
    super.debugShowCheckedModeBanner,
  });
}

abstract class AppLifecycle {
  void onInit() {}
  void onClose() {}
}

class AppFeatureState extends ChangeNotifier implements AppLifecycle {
  @override
  void onInit() {}

  @override
  void onClose() {
    dispose();
  }

  void update() => notifyListeners();
}

class AppResource extends ChangeNotifier implements AppLifecycle {
  @override
  void onInit() {}

  @override
  void onClose() {
    dispose();
  }
}

abstract class AppModule {
  void dependencies();
}

class AppSignalBuilder extends StatefulWidget {
  const AppSignalBuilder(this.builder, {super.key});

  final Widget Function() builder;

  @override
  State<AppSignalBuilder> createState() => _AppSignalBuilderState();
}

class _AppSignalBuilderState extends State<AppSignalBuilder> {
  final Set<Listenable> _subscriptions = <Listenable>{};

  @override
  void dispose() {
    for (final listenable in _subscriptions) {
      listenable.removeListener(_changed);
    }
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final previous = _ReactiveTracker.current;
    final captured = <Listenable>{};
    _ReactiveTracker.current = captured;
    try {
      final built = widget.builder();
      for (final old in _subscriptions.difference(captured)) {
        old.removeListener(_changed);
      }
      for (final next in captured.difference(_subscriptions)) {
        next.addListener(_changed);
      }
      _subscriptions
        ..clear()
        ..addAll(captured);
      return built;
    } catch (e, stack) {
      debugPrint('[AppSignalBuilder] Catch error during build: $e\n$stack');
      return Material(
        color: const Color(0xFF1E1E24),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    LucideIcons.circle_exclamation_point,
                    color: Colors.redAccent,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppCopy.text('uide98eb3e'),
                    style: TextStyle(
                      color: Colors.redAccent.shade100,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    '$e',
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppCopy.text('ui910d6c54'),
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    '$stack',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    } finally {
      _ReactiveTracker.current = previous;
    }
  }
}

class _ReactiveTracker {
  static Set<Listenable>? current;
}
