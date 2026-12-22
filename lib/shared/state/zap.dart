import 'package:zap/l10n/app_copy.dart';
// ignore_for_file: non_constant_identifier_names, constant_identifier_names

import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/core/widgets/adaptive_sheet.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

part 'zap_lifecycle.dart';
part 'zap_signals.dart';
part 'zap_utils.dart';
part 'zap_ui.dart';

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

  /// Central log gate. debugPrint only runs in debug builds; Crashlytics
  /// breadcrumbs stay on in release. Callers: never pass raw uids, emails,
  /// or tokens here — pass a short hash or a static message instead.
  static void log(String message, {Object? error, StackTrace? stackTrace}) {
    if (kDebugMode) {
      debugPrint('[AppLog] $message');
    }
    try {
      if (CapabilityDetector.hasFirebaseCrashlyticsSupport() &&
          Firebase.apps.isNotEmpty) {
        FirebaseCrashlytics.instance.log(message);
        if (error != null) {
          FirebaseCrashlytics.instance
              .recordError(error, stackTrace, reason: message);
        }
      }
    } catch (_) {}
  }

  static Future<T?> dialog<T>(
    Widget widget, {
    bool barrierDismissible = true,
  }) =>
      _showZapDialog<T>(widget, barrierDismissible: barrierDismissible);

  static Future<T?> bottomSheet<T>(
    Widget widget, {
    bool isScrollControlled = true,
    bool ignoreSafeArea = false,
    Color? backgroundColor,
  }) =>
      _showZapBottomSheet<T>(
        widget,
        isScrollControlled: isScrollControlled,
        ignoreSafeArea: ignoreSafeArea,
        backgroundColor: backgroundColor,
      );

  static void back<T>({T? result, bool closeOverlays = false}) =>
      _zapBack<T>(result: result, closeOverlays: closeOverlays);

  static Future<T?> to<T>(
    Object page, {
    Transition? transition,
  }) =>
      _zapTo<T>(page, transition: transition);

  static Future<T?> toNamed<T>(String location, {Object? arguments}) =>
      _zapToNamed<T>(location, arguments: arguments);

  static Future<void> offAllNamed(String location, {Object? arguments}) =>
      _zapOffAllNamed(location, arguments: arguments);

  static Future<void> offNamed(String location, {Object? arguments}) =>
      _zapOffNamed(location, arguments: arguments);

  static Object? get arguments => _arguments;

  static Future<T?>? snackbar<T>(
    String title,
    String message, {
    SnackPosition snackPosition = SnackPosition.top,
  }) =>
      _zapSnackbar<T>(title, message, snackPosition: snackPosition);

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
  }) =>
      _zapDefaultDialog<T>(
        title: title,
        middleText: middleText,
        content: content,
        confirm: confirm,
        cancel: cancel,
        textConfirm: textConfirm,
        textCancel: textCancel,
        confirmTextColor: confirmTextColor,
        buttonColor: buttonColor,
        onConfirm: onConfirm,
      );

  static Future<T?>? rawSnackbar<T>({
    SnackStyle snackStyle = SnackStyle.floating,
    SnackPosition snackPosition = SnackPosition.bottom,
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
  }) =>
      _zapRawSnackbar<T>(
        snackStyle: snackStyle,
        snackPosition: snackPosition,
        margin: margin,
        borderRadius: borderRadius,
        padding: padding,
        backgroundColor: backgroundColor,
        borderColor: borderColor,
        borderWidth: borderWidth,
        duration: duration,
        animationDuration: animationDuration,
        boxShadows: boxShadows,
        shouldIconPulse: shouldIconPulse,
        isDismissible: isDismissible,
        forwardAnimationCurve: forwardAnimationCurve,
        reverseAnimationCurve: reverseAnimationCurve,
        messageText: messageText,
      );

  static bool get isSnackbarOpen => false;
  static bool get isDarkMode => theme.brightness == Brightness.dark;

  static void closeCurrentSnackbar() => _zapCloseCurrentSnackbar();

  static void closeAllSnackbars() => _zapCloseAllSnackbars();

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

  static bool? get isDialogOpen => _zapIsDialogOpen();
}
