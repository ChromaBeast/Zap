// ignore_for_file: non_constant_identifier_names, constant_identifier_names

import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final appRootNavigatorKey = GlobalKey<NavigatorState>();

typedef InstanceBuilder<T> = T Function();

class Zap {
  static final Map<Type, Object> _instances = <Type, Object>{};
  static final Map<Type, InstanceBuilder<Object>> _builders =
      <Type, InstanceBuilder<Object>>{};
  static final Set<String> _missingDependencyWarnings = <String>{};
  static Object? _arguments;
  static bool testMode = false;
  static bool diagnosticsEnabled = false;

  static BuildContext? get context {
    try {
      return appRootNavigatorKey.currentContext;
    } catch (_) {
      return null;
    }
  }

  static String get currentRoute {
    final ctx = context;
    if (ctx == null) return '';
    try {
      return GoRouterState.of(ctx).uri.path;
    } catch (_) {
      return '';
    }
  }

  static ThemeData get theme => Theme.of(context!);
  static TextTheme get textTheme => theme.textTheme;
  static double get height {
    final ctx = context;
    if (ctx == null) return 0;
    return MediaQuery.sizeOf(ctx).height;
  }

  static T put<T>(T dependency, {bool permanent = false}) {
    _instances[T] = dependency as Object;
    if (dependency is AppLifecycle) dependency.onInit();
    return dependency;
  }

  static void lazyPut<T>(
    T Function() builder, {
    bool fenix = false,
  }) {
    _builders[T] = () => builder() as Object;
  }

  static bool isRegistered<T>() =>
      _instances.containsKey(T) || _builders.containsKey(T);

  static T find<T>() {
    final existing = _instances[T];
    if (existing != null) return existing as T;
    final builder = _builders[T];
    if (builder == null) {
      throw StateError('No Zap dependency registered for $T');
    }
    final created = builder() as T;
    put<T>(created);
    return created;
  }

  static T? maybeFind<T>({String? from, bool logOnFailure = true}) {
    try {
      return find<T>();
    } catch (error) {
      if (logOnFailure) {
        final origin = from?.trim();
        final route = currentRoute;
        final cacheKey = '${T.toString()}|${origin ?? 'unknown'}|$route';
        if (_missingDependencyWarnings.add(cacheKey)) {
          final sourceLabel =
              origin == null || origin.isEmpty ? '' : ' from $origin';
          final routeLabel = route.isEmpty ? '<unknown>' : route;
          log(
            '[Zap] Missing dependency <$T>$sourceLabel on route '
            '"$routeLabel" (${error.runtimeType}: $error)',
          );
        }
      }
      return null;
    }
  }

  static Future<void> delete<T>({bool force = false}) async {
    final existing = _instances.remove(T);
    if (existing is AppLifecycle) existing.onClose();
  }

  static void log(String message) {
    debugPrint('[ZapLog] $message');
  }

  static Future<T?> dialog<T>(
    Widget widget, {
    bool barrierDismissible = true,
  }) {
    final ctx = context;
    if (ctx == null) return Future<T?>.value();
    return showDialog<T>(
      context: ctx,
      barrierDismissible: barrierDismissible,
      builder: (_) => widget,
    );
  }

  static Future<T?> bottomSheet<T>(
    Widget widget, {
    bool isScrollControlled = true,
    bool ignoreSafeArea = false,
    Color? backgroundColor,
  }) {
    return showModalBottomSheet<T>(
      context: context!,
      isScrollControlled: isScrollControlled,
      useSafeArea: !ignoreSafeArea,
      backgroundColor: backgroundColor,
      builder: (_) => widget,
    );
  }

  static void back<T>({T? result, bool closeOverlays = false}) {
    final nav = appRootNavigatorKey.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop<T>(result);
    }
  }

  static Future<T?> to<T>(
    Object page, {
    Transition? transition,
  }) {
    final Widget child = page is Widget Function() ? page() : page as Widget;
    return appRootNavigatorKey.currentState!.push<T>(
      MaterialPageRoute<T>(builder: (_) => child),
    );
  }

  static Future<T?> toNamed<T>(String location, {Object? arguments}) async {
    _arguments = arguments;
    context!.push(location);
    return null;
  }

  static Future<void> offAllNamed(String location, {Object? arguments}) async {
    _arguments = arguments;
    context!.go(location);
  }

  static Future<void> offNamed(String location, {Object? arguments}) async {
    _arguments = arguments;
    context!.go(location);
  }

  static Object? get arguments => _arguments;

  static Future<T?>? snackbar<T>(
    String title,
    String message, {
    SnackPosition snackPosition = SnackPosition.TOP,
  }) {
    return rawSnackbar<T>(
      messageText: Text('$title\n$message'),
      snackPosition: snackPosition,
    );
  }

  static Future<T?> defaultDialog<T>({
    String? title,
    String? middleText,
    Widget? content,
    Widget? confirm,
    Widget? cancel,
    String? textConfirm,
    String? textCancel,
    Color? confirmTextColor,
    Color? buttonColor,
    VoidCallback? onConfirm,
  }) {
    return dialog<T>(
      AlertDialog(
        title: title == null ? null : Text(title),
        content: content ?? (middleText == null ? null : Text(middleText)),
        actions: [
          if (cancel != null)
            cancel
          else if (textCancel != null)
            TextButton(onPressed: back, child: Text(textCancel)),
          if (confirm != null)
            confirm
          else if (textConfirm != null)
            FilledButton(
              style: buttonColor == null
                  ? null
                  : FilledButton.styleFrom(backgroundColor: buttonColor),
              onPressed: onConfirm,
              child: Text(
                textConfirm,
                style: confirmTextColor == null
                    ? null
                    : TextStyle(color: confirmTextColor),
              ),
            ),
        ],
      ),
    );
  }

  static Future<T?>? rawSnackbar<T>({
    SnackStyle snackStyle = SnackStyle.FLOATING,
    SnackPosition snackPosition = SnackPosition.BOTTOM,
    EdgeInsets margin = EdgeInsets.zero,
    double borderRadius = 0,
    EdgeInsets padding = const EdgeInsets.all(16),
    Color? backgroundColor,
    Color? borderColor,
    double borderWidth = 0,
    Duration duration = const Duration(seconds: 3),
    Duration animationDuration = const Duration(milliseconds: 250),
    List<BoxShadow>? boxShadows,
    bool shouldIconPulse = false,
    bool isDismissible = true,
    Curve forwardAnimationCurve = Curves.easeOut,
    Curve reverseAnimationCurve = Curves.easeIn,
    Widget? messageText,
  }) {
    final ctx = context;
    if (ctx == null) return null;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: messageText ?? const SizedBox.shrink(),
        duration: duration,
        behavior: SnackBarBehavior.floating,
        margin: margin,
        padding: padding,
        backgroundColor: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: borderColor == null
              ? BorderSide.none
              : BorderSide(color: borderColor, width: borderWidth),
        ),
      ),
    );
    return null;
  }

  static bool get isSnackbarOpen => false;
  static bool get isDarkMode => theme.brightness == Brightness.dark;

  static void closeCurrentSnackbar() {
    final ctx = context;
    if (ctx != null) ScaffoldMessenger.of(ctx).hideCurrentSnackBar();
  }

  static void closeAllSnackbars() {
    final ctx = context;
    if (ctx != null) ScaffoldMessenger.of(ctx).clearSnackBars();
  }

  static void updateLocale(Locale locale) {}

  static bool isPrepared<T>() => isRegistered<T>();

  static Future<void> reset() async {
    for (final existing in _instances.values.toList().reversed) {
      if (existing is AppLifecycle) existing.onClose();
    }
    _instances.clear();
    _builders.clear();
    _missingDependencyWarnings.clear();
    _arguments = null;
    testMode = false;
    diagnosticsEnabled = false;
  }

  static bool? get isDialogOpen {
    final nav = appRootNavigatorKey.currentState;
    return nav == null ? false : nav.canPop();
  }
}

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
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Render Error in AppSignalBuilder:',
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
                  const Text(
                    'Stack Trace:',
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
                      fontSize: 11,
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

class AppSubscription {
  AppSubscription(this._dispose);

  final VoidCallback _dispose;

  void dispose() => _dispose();
}

AppSubscription listenSignal<T>(
    Listenable rx, void Function(T value) callback) {
  T currentValue() {
    final dynamic dynamicReactive = rx;
    return dynamicReactive.value as T;
  }

  void listener() => callback(currentValue());
  rx.addListener(listener);
  return AppSubscription(() => rx.removeListener(listener));
}

class AppSignal<T> extends ChangeNotifier {
  AppSignal(this._value);

  T _value;
  final StreamController<T> _streamController = StreamController<T>.broadcast();
  final List<StreamSubscription<T>> _subscriptions = [];

  T get value {
    _ReactiveTracker.current?.add(this);
    return _value;
  }

  set value(T next) {
    if (identical(_value, next) || _value == next) return;
    _value = next;
    _streamController.add(next);
    notifyListeners();
  }

  Stream<T> get stream => _streamController.stream;

  void bindStream(Stream<T> stream) {
    final sub = stream.listen((next) => value = next);
    _subscriptions.add(sub);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _streamController.close();
    super.dispose();
  }
}

class NullableAppSignal<T> extends AppSignal<T?> {
  NullableAppSignal([super.value]);
}

class AppSignalList<E> extends ListBase<E> with ChangeNotifier {
  AppSignalList([Iterable<E> values = const []]) : _items = List<E>.of(values);

  final List<E> _items;
  final StreamController<List<E>> _streamController =
      StreamController<List<E>>.broadcast();

  @override
  void dispose() {
    _streamController.close();
    super.dispose();
  }

  List<E> get value {
    _ReactiveTracker.current?.add(this);
    return List<E>.unmodifiable(_items);
  }

  set value(List<E> next) {
    _items
      ..clear()
      ..addAll(next);
    _changed();
  }

  Stream<List<E>> get stream => _streamController.stream;

  StreamSubscription<List<E>> listen(
    void Function(List<E> event) onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  int get length {
    _ReactiveTracker.current?.add(this);
    return _items.length;
  }

  @override
  set length(int newLength) {
    _items.length = newLength;
    _changed();
  }

  @override
  E operator [](int index) {
    _ReactiveTracker.current?.add(this);
    return _items[index];
  }

  @override
  void operator []=(int index, E value) {
    _items[index] = value;
    _changed();
  }

  @override
  void add(E element) {
    _items.add(element);
    _changed();
  }

  @override
  void addAll(Iterable<E> iterable) {
    _items.addAll(iterable);
    _changed();
  }

  @override
  void clear() {
    _items.clear();
    _changed();
  }

  void assignAll(Iterable<E> values) {
    _items
      ..clear()
      ..addAll(values);
    _changed();
  }

  void refresh() => _changed();

  void _changed() {
    _streamController.add(value);
    notifyListeners();
  }
}

class AppSignalMap<K, V> extends MapBase<K, V> with ChangeNotifier {
  AppSignalMap([Map<K, V> values = const {}]) : _items = Map<K, V>.of(values);

  final Map<K, V> _items;

  @override
  V? operator [](Object? key) {
    _ReactiveTracker.current?.add(this);
    return _items[key];
  }

  @override
  void operator []=(K key, V value) {
    _items[key] = value;
    notifyListeners();
  }

  @override
  void clear() {
    _items.clear();
    notifyListeners();
  }

  @override
  Iterable<K> get keys {
    _ReactiveTracker.current?.add(this);
    return _items.keys;
  }

  void assignAll(Map<K, V> values) {
    _items
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  @override
  V? remove(Object? key) {
    final removed = _items.remove(key);
    notifyListeners();
    return removed;
  }
}

class AppSignalSet<E> extends SetBase<E> with ChangeNotifier {
  AppSignalSet([Iterable<E> values = const {}]) : _items = Set<E>.of(values);

  final Set<E> _items;

  @override
  bool add(E value) {
    final changed = _items.add(value);
    if (changed) notifyListeners();
    return changed;
  }

  @override
  bool contains(Object? element) {
    _ReactiveTracker.current?.add(this);
    return _items.contains(element);
  }

  @override
  Iterator<E> get iterator {
    _ReactiveTracker.current?.add(this);
    return _items.iterator;
  }

  @override
  int get length {
    _ReactiveTracker.current?.add(this);
    return _items.length;
  }

  @override
  E? lookup(Object? element) => _items.lookup(element);

  @override
  bool remove(Object? value) {
    final changed = _items.remove(value);
    if (changed) notifyListeners();
    return changed;
  }

  @override
  Set<E> toSet() => Set<E>.of(_items);
}

typedef AppSignalBool = AppSignal<bool>;
typedef AppSignalInt = AppSignal<int>;
typedef AppSignalDouble = AppSignal<double>;
typedef AppSignalString = AppSignal<String>;

NullableAppSignal<String> nullableAppSignalString([String? value]) =>
    NullableAppSignal<String>(value);

class AppUtils {
  static bool isEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }

  static bool isNullOrBlank(String? value) =>
      value == null || value.trim().isEmpty;
}

class AppPlatform {
  static bool get isWeb => kIsWeb;
  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  static bool get isMacOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;
  static bool get isWindows =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
  static bool get isLinux =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.linux;
  static bool get isMobile => isAndroid || isIOS;
  static bool get isDesktop => isMacOS || isWindows || isLinux;
}

enum SnackStyle { FLOATING }

enum SnackPosition { TOP, BOTTOM }

enum Transition {
  rightToLeft,
  leftToRight,
  upToDown,
  downToUp,
  fade,
  cupertino
}

extension AppStringX on String {
  String? get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}

extension FirstWhereOrNullIterableX<E> on Iterable<E> {
  E? firstWhereOrNull(bool Function(E element) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}

extension AppSignalObjectX<T> on T {
  AppSignal<T> get signal => AppSignal<T>(this);
}

extension AppAppSignalListX<E> on List<E> {
  AppSignalList<E> get signal => AppSignalList<E>(this);
}

extension AppAppSignalSetX<E> on Set<E> {
  AppSignalSet<E> get signal => AppSignalSet<E>(this);
}

extension AppAppSignalMapX<K, V> on Map<K, V> {
  AppSignalMap<K, V> get signal => AppSignalMap<K, V>(this);
}
