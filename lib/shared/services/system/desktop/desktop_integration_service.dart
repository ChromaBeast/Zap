import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/state/zap.dart';

class DesktopIntegrationService extends AppResource {
  DesktopIntegrationService({GetStorage? storage, MethodChannel? channel})
      : _storage = storage ?? GetStorage(),
        _channel = channel ?? const MethodChannel('zap/desktop');

  final GetStorage _storage;
  final MethodChannel _channel;
  final List<List<String>> _pending = [];
  Future<void> Function(List<String>)? onLaunch;
  Future<void> Function()? onQuit;
  void Function()? onSettings;
  bool _draining = false;
  bool available = false;
  bool _active = false;
  bool get closeToTray => _storage.read<bool>('desktop.closeToTray') ?? true;
  bool get startWithWindows => _storage.read<bool>('desktop.startup') ?? false;
  bool get sendToEnabled => _storage.read<bool>('desktop.sendTo') ?? false;

  Future<void> initialize() async {
    if (!Platform.isWindows) return;
    _channel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'launch':
          _pending.add((call.arguments as List).whereType<String>().toList());
          await drainLaunches();
        case 'settings':
          onSettings?.call();
        case 'quitRequest':
          if (onQuit != null) {
            await onQuit!();
          } else {
            await quit();
          }
        case 'firstClose':
          await _storage.write('desktop.explained', true);
      }
    });
    try {
      await updateConfiguration();
      await _channel.invokeMethod<void>('ready');
    } on PlatformException catch (error) {
      Zap.log('Desktop integration unavailable: ${error.code}');
    } on MissingPluginException {
      Zap.log('Desktop integration channel unavailable.');
    }
  }

  Future<void> drainLaunches() async {
    if (_draining || onLaunch == null) return;
    _draining = true;
    try {
      while (_pending.isNotEmpty && onLaunch != null) {
        await onLaunch!(_pending.removeAt(0));
      }
    } finally {
      _draining = false;
    }
  }

  Future<void> setCloseToTray(bool value) async {
    await _storage.write('desktop.closeToTray', value);
    await updateConfiguration();
  }

  Future<void> setStartup(bool value) =>
      _registration('setStartup', 'desktop.startup', value);
  Future<void> setSendTo(bool value) =>
      _registration('setSendTo', 'desktop.sendTo', value);
  Future<void> _registration(String method, String key, bool value) async {
    final success =
        await _channel.invokeMethod<bool>(method, {'enabled': value});
    if (success != true) {
      throw PlatformException(code: 'desktop_registration_failed');
    }
    await _storage.write(key, value);
  }

  Future<void> setActive(bool value) async {
    if (value == _active) return;
    _active = value;
    await updateConfiguration();
  }

  Future<void> updateConfiguration() async {
    if (!Platform.isWindows) return;
    final hi = _storage.read<String>('app.locale')?.startsWith('hi') ?? false;
    available = await _channel.invokeMethod<bool>('configure', {
          'closeToTray': closeToTray,
          'explained': _storage.read<bool>('desktop.explained') ?? false,
          'openLabel': hi ? 'ज़ैप खोलें' : 'Open Zap',
          'settingsLabel': hi ? 'सेटिंग्स' : 'Settings',
          'quitLabel': hi ? 'बंद करें' : 'Quit',
          'statusLabel': _active
              ? (hi ? 'ज़ैप — ट्रांसफर चल रहा है' : 'Zap — Transferring')
              : (hi
                  ? 'ज़ैप — प्राप्त करने के लिए तैयार'
                  : 'Zap — Ready to receive'),
          'closeMessage': hi
              ? 'ज़ैप सिस्टम ट्रे में चल रहा है। बंद करने के लिए ट्रे मेनू का उपयोग करें।'
              : 'Zap is still running in the system tray. Use the tray menu to quit.',
        }) ??
        false;
  }

  Future<void> show() => _channel.invokeMethod<void>('show');
  Future<void> quit() => _channel.invokeMethod<void>('quit');
}
