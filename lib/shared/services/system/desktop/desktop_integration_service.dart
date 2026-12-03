import 'dart:async';
import 'dart:ui' show Locale;
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/l10n/app_localizations.dart';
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
    if (!AppPlatform.isWindows) return;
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
    if (!AppPlatform.isWindows) return;
    final copy = lookupAppLocalizations(_trayLocale());
    available = await _channel.invokeMethod<bool>('configure', {
          'closeToTray': closeToTray,
          'explained': _storage.read<bool>('desktop.explained') ?? false,
          'openLabel': copy.trayOpenZap,
          'settingsLabel': copy.settingsTitle,
          'quitLabel': copy.uic7b3d356,
          'statusLabel':
              _active ? copy.trayStatusTransferring : copy.trayStatusReady,
          'closeMessage': copy.trayCloseMessage,
        }) ??
        false;
  }

  /// Tray copy follows the saved app language; unsupported codes use English.
  Locale _trayLocale() {
    final code = _storage.read<String>('app.locale')?.split('_').first;
    return AppLocalizations.supportedLocales.firstWhere(
      (locale) => locale.languageCode == code,
      orElse: () => const Locale('en'),
    );
  }

  Future<void> show() => _channel.invokeMethod<void>('show');
  Future<void> quit() => _channel.invokeMethod<void>('quit');
}
