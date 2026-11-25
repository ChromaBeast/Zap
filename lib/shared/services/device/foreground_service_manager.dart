import 'dart:async';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/state/zap.dart';

/// Identity-based leases prevent overlapping transfers from stopping protection.
class ForegroundServiceManager {
  static const _channel = MethodChannel('zap/foreground_service');
  static final Map<String, void Function(String)?> _leases = {};
  static Future<void> _operations = Future.value();
  static String? _iosTaskId;
  static bool _nativeRunning = false;
  static bool _appUpdatePending = false;
  static bool get isRunning => _leases.isNotEmpty;
  static Set<String> get activeTransferIds => Set.unmodifiable(_leases.keys);

  /// Reserve the idle interval until the updater exits this process.
  static bool tryBeginAppUpdate() {
    if (isRunning || _appUpdatePending) return false;
    _appUpdatePending = true;
    return true;
  }

  static void cancelAppUpdate() => _appUpdatePending = false;

  static Future<void> initialize() async {
    if (kIsWeb || (!PlatformDetector.isAndroid && !PlatformDetector.isIOS)) {
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onExpired' || call.method == 'onTimeout') {
        handleInterruption('background_service_timeout');
        Zap.log('Transfer background protection expired; recovery retained.');
      }
    });
  }

  static Future<void> start(
      {String transferId = 'legacy', void Function(String)? onInterrupted}) {
    if (_appUpdatePending) {
      throw StateError('Zap is restarting to install an update.');
    }
    _leases.putIfAbsent(transferId, () => onInterrupted);
    return _synchronize();
  }

  static Future<void> stop({String transferId = 'legacy'}) {
    _leases.remove(transferId);
    return _synchronize();
  }

  static Future<void> _synchronize() {
    return _operations = _operations.then((_) async {
      if (kIsWeb) return;
      if (PlatformDetector.isWindows) {
        await Zap.maybeFind<DesktopIntegrationService>()?.setActive(isRunning);
        return;
      }
      if (PlatformDetector.isMacOS) {
        await const MethodChannel('zap/macos')
            .invokeMethod<void>('setTransferActive', {'active': isRunning});
        return;
      }
      if (!PlatformDetector.isAndroid && !PlatformDetector.isIOS) return;
      try {
        if (isRunning && !_nativeRunning) {
          final hi = GetStorage().read<String>('app.locale') == 'hi';
          final result = await _channel.invokeMethod<Object>('start', {
            'title': hi ? 'ट्रांसफर चल रहा है' : 'File transfer active',
            'body': hi
                ? 'ज़ैप बैकग्राउंड में ट्रांसफर जारी रख रहा है'
                : 'Zap is keeping your transfer active in the background',
          });
          if (PlatformDetector.isIOS) _iosTaskId = result as String?;
          _nativeRunning =
              PlatformDetector.isAndroid ? result == true : _iosTaskId != null;
          if (!_nativeRunning) {
            throw PlatformException(code: 'background_service_start_failed');
          }
        } else if (!isRunning && _nativeRunning) {
          await _channel.invokeMethod<Object>('stop', {'taskId': _iosTaskId});
          _nativeRunning = false;
          _iosTaskId = null;
        }
      } on PlatformException catch (error) {
        handleInterruption(error.code);
      } on MissingPluginException {
        // Background receive isolates already own their foreground service.
        Zap.log('Foreground service channel unavailable in this engine.');
      }
    }).catchError((Object error) {
      Zap.log('Background protection failed: $error');
    });
  }

  /// Forgets every lease and pending native call without running callbacks.
  /// The bundled test run shares one isolate across test files, and a call
  /// queued inside a finished widget test's fake clock never completes.
  @visibleForTesting
  static void resetForTesting() {
    _leases.clear();
    _operations = Future.value();
    _iosTaskId = null;
    _nativeRunning = false;
    _appUpdatePending = false;
  }

  /// Releases all protection and informs each transport to retain recovery state.
  static void handleInterruption(String reason) {
    final callbacks = List.of(_leases.values);
    _leases.clear();
    _nativeRunning = false;
    _iosTaskId = null;
    for (final callback in callbacks) {
      callback?.call(reason);
    }
  }
}
