import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';

class ForegroundServiceManager {
  static const _channel = MethodChannel('zap/foreground_service');
  static int _activeCount = 0;
  static String? _iosTaskId;

  static bool get isRunning => _activeCount > 0;

  /// Must be called once at app startup (before any transfers) to register
  /// the native → Dart callback handler. Currently only used on iOS to handle
  /// the expiration notification when the OS kills a background task early.
  static Future<void> initialize() async {
    if (kIsWeb || !Platform.isIOS) return;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onExpired') {
        Zap.log(
          'ForegroundServiceManager: iOS background task expired by OS — resetting state. '
          '(was count: $_activeCount, taskId: $_iosTaskId)',
        );
        _activeCount = 0;
        _iosTaskId = null;
      }
    });
  }

  static Future<void> start() async {
    if (kIsWeb) return;
    _activeCount++;
    if (_activeCount > 1) {
      Zap.log('ForegroundServiceManager: Service already running (active count: $_activeCount)');
      return;
    }

    if (Platform.isAndroid) {
      try {
        final success = await _channel.invokeMethod<bool>('start') ?? false;
        if (success) {
          Zap.log('ForegroundServiceManager: Foreground service started (active count: $_activeCount)');
        }
      } catch (e) {
        Zap.log('ForegroundServiceManager: Failed to start foreground service: $e');
      }
    } else if (Platform.isIOS) {
      try {
        final taskId = await _channel.invokeMethod<String>('start');
        if (taskId != null) {
          _iosTaskId = taskId;
          Zap.log('ForegroundServiceManager: iOS background task started: $taskId (active count: $_activeCount)');
        }
      } catch (e) {
        Zap.log('ForegroundServiceManager: Failed to start iOS background task: $e');
      }
    }
  }

  static Future<void> stop() async {
    if (kIsWeb) return;
    if (_activeCount == 0) return;
    _activeCount--;
    if (_activeCount > 0) {
      Zap.log('ForegroundServiceManager: Service still needed (active count: $_activeCount)');
      return;
    }

    if (Platform.isAndroid) {
      try {
        final success = await _channel.invokeMethod<bool>('stop') ?? false;
        if (success) {
          Zap.log('ForegroundServiceManager: Foreground service stopped');
        }
      } catch (e) {
        Zap.log('ForegroundServiceManager: Failed to stop foreground service: $e');
      }
    } else if (Platform.isIOS) {
      if (_iosTaskId == null) return;
      try {
        final success = await _channel.invokeMethod<bool>('stop', {'taskId': _iosTaskId}) ?? false;
        if (success) {
          Zap.log('ForegroundServiceManager: iOS background task stopped: $_iosTaskId');
          _iosTaskId = null;
        }
      } catch (e) {
        Zap.log('ForegroundServiceManager: Failed to stop iOS background task: $e');
      }
    }
  }
}
