import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart'
    as sys;
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'turn_credentials_model.dart';

export 'turn_credentials_model.dart';

class TurnCredentialsService {
  TurnCredentialsService({
    FirebaseFunctions? functions,
    DateTime Function()? clock,
    bool Function()? hasAuthenticatedUser,
    Future<void> Function({bool requireVerifiedEmail})? authGuard,
    Future<dynamic> Function(FirebaseFunctions?, String, Map<String, Object?>?)?
        invokeFunction,
    this.enablePersistentCache = true,
  })  : _functions = functions,
        _invokeFunction = invokeFunction ?? zapInvokeFunction,
        _clock = clock ?? DateTime.now,
        _hasAuthenticatedUser =
            hasAuthenticatedUser ?? _defaultHasAuthenticatedUser,
        _authGuard = authGuard ?? ensureCallableAuthReady;

  static const Duration defaultTtl = Duration(hours: 1);
  static const Duration minTtl = Duration(minutes: 1);
  static const Duration maxTtl = Duration(hours: 2);
  static const String _persistentTurnCacheKey =
      'persistent_turn_credentials_v1';

  // Keep null in production so desktop calls use the authenticated REST path.
  final FirebaseFunctions? _functions;
  final Future<dynamic> Function(
      FirebaseFunctions?, String, Map<String, Object?>?) _invokeFunction;
  final DateTime Function() _clock;
  final bool Function() _hasAuthenticatedUser;
  final Future<void> Function({bool requireVerifiedEmail}) _authGuard;
  final bool enablePersistentCache;

  TurnCredentials? _cachedCredentials;
  Future<TurnCredentials?>? _refresh;

  static bool _relayUnavailableNotified = false;

  void _notifyRelayUnavailableOnce() {
    if (_relayUnavailableNotified) return;
    _relayUnavailableNotified = true;
    if (!Zap.isRegistered<sys.SystemNoticeService>()) return;
    unawaited(
      Zap.find<sys.SystemNoticeService>().addNotice(
        title: AppCopy.text('uieaf9dad1'),
        message: AppCopy.text('uia966d0f0'),
        type: 'turn_unavailable',
        metadata: 'turn_unavailable_session',
      ),
    );
  }

  TurnCredentials? _loadPersistentCache() {
    if (!enablePersistentCache) return null;
    try {
      final box = GetStorage();
      final data = box.read<Map>(_persistentTurnCacheKey);
      if (data != null) {
        final creds = TurnCredentials.fromMap(data);
        if (!creds.isExpiredAt(_clock())) return creds;
      }
    } catch (_) {}
    return null;
  }

  void _savePersistentCache(TurnCredentials credentials) {
    if (!enablePersistentCache) return;
    try {
      GetStorage().write(_persistentTurnCacheKey, credentials.toMap());
    } catch (_) {}
  }

  void _clearPersistentCache() {
    if (!enablePersistentCache) return;
    try {
      GetStorage().remove(_persistentTurnCacheKey);
    } catch (_) {}
  }

  Future<TurnCredentials?> getCredentials({
    bool force = false,
    Duration ttl = defaultTtl,
    Duration refreshWindow = TurnCredentials.expirySkew,
  }) async {
    if (!force) {
      final cached = _cachedCredentials ?? _loadPersistentCache();
      if (cached != null) {
        _cachedCredentials = cached;
        if (!cached.needsRefreshAt(_clock(), refreshWindow: refreshWindow)) {
          return cached;
        }
      }

      final inFlightRefresh = _refresh;
      if (inFlightRefresh != null) return inFlightRefresh;
    }

    if (!_hasAuthenticatedUser()) return _fallbackCachedCredentials();

    final refresh = () async {
      try {
        await _authGuard(requireVerifiedEmail: true);
        final result = await _invokeWithAuthRetry(
          'GetTurnCredentials',
          <String, Object>{'ttlSeconds': _normalizeTtl(ttl).inSeconds},
        );

        final credentials =
            TurnCredentials.fromCallableData(result, now: _clock());
        _cachedCredentials = credentials;
        _savePersistentCache(credentials);
        return credentials;
      } on ZapCallableException catch (error) {
        Zap.log('WebRTC: Failed to fetch TURN credentials: $error');
        _notifyRelayUnavailableOnce();
        return _fallbackCachedCredentials();
      } catch (error) {
        Zap.log('WebRTC: Failed to parse TURN credentials: $error');
        return _fallbackCachedCredentials();
      } finally {
        _refresh = null;
      }
    }();

    _refresh = refresh;
    return refresh;
  }

  void clearCache() {
    _cachedCredentials = null;
    _refresh = null;
    _clearPersistentCache();
  }

  bool cachedCredentialsExpireWithin(Duration window) {
    final cached = _cachedCredentials ?? _loadPersistentCache();
    if (cached == null) return true;
    _cachedCredentials = cached;
    return cached.expiresAt.isBefore(_clock().add(window));
  }

  TurnCredentials? _fallbackCachedCredentials() {
    final cached = _cachedCredentials ?? _loadPersistentCache();
    if (cached != null && !cached.isExpiredAt(_clock())) {
      _cachedCredentials = cached;
      return cached;
    }
    return null;
  }

  Duration _normalizeTtl(Duration ttl) {
    if (ttl < minTtl) return minTtl;
    if (ttl > maxTtl) return maxTtl;
    return ttl;
  }

  static bool _defaultHasAuthenticatedUser() {
    if (!Zap.isRegistered<AuthService>()) return true;
    return Zap.find<AuthService>().hasVerifiedSession;
  }

  Future<dynamic> _invokeWithAuthRetry(
      String name, Map<String, Object> args) async {
    try {
      return await _invokeFunction(_functions, name, args);
    } on ZapCallableException catch (error) {
      if (error.code != 'unauthenticated') rethrow;
      Zap.log(
          'TurnCredentialsService: callable unauthenticated; retrying once.');
      await _authGuard(requireVerifiedEmail: true);
      return await _invokeFunction(_functions, name, args);
    }
  }
}
