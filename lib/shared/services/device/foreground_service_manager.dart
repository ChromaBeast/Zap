import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:zap/shared/state/app_runtime.dart';

class ForegroundServiceManager {
  static const _channel = MethodChannel('zap/foreground_service');
  static bool _isRunning = false;

  static bool get isRunning => _isRunning;

  static Future<void> start() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final success = await _channel.invokeMethod<bool>('start') ?? false;
      if (success) {
        _isRunning = true;
        Zap.log('ForegroundServiceManager: Foreground service started');
      }
    } catch (e) {
      Zap.log('ForegroundServiceManager: Failed to start foreground service: $e');
    }
  }

  static Future<void> stop() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final success = await _channel.invokeMethod<bool>('stop') ?? false;
      if (success) {
        _isRunning = false;
        Zap.log('ForegroundServiceManager: Foreground service stopped');
      }
    } catch (e) {
      Zap.log('ForegroundServiceManager: Failed to stop foreground service: $e');
    }
  }
}
