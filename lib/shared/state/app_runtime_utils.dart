part of 'app_runtime.dart';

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

enum SnackStyle { floating }

enum SnackPosition { top, bottom }

enum Transition {
  rightToLeft,
  leftToRight,
  upToDown,
  downToUp,
  fade,
  cupertino,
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
