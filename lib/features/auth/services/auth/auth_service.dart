import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/analytics/telemetry_consent.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/features/app_shell/bindings/app_shell_binding.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

part 'auth_service_session_invalidation.dart';
part 'auth_service_handle.dart';
part 'auth_user_directory.dart';

class AuthService extends AppResource implements SmartTransferAuthGateway {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  StreamSubscription<User?>? _authSyncSub;
  String? _lastSyncedDirectoryKey;
  String? _cachedHandleUserId;
  String? _cachedHandle;
  bool _handleCacheReady = false;

  /// Whether this instance wipes local data left by another account. Off in
  /// the background isolate, whose view of the stored owner can be out of date.
  final bool _ownsLocalData;
  Future<void> _localDataClaim = Future<void>.value();

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    bool ownsLocalData = true,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _ownsLocalData = ownsLocalData;

  final _user = NullableAppSignal<User>();
  final _isReady = false.signal;

  User? get user => _user.value;
  bool get isReady => _isReady.value;
  bool get hasVerifiedSession {
    final current = user;
    return current != null && !current.isAnonymous && current.emailVerified;
  }

  /// Auth events, held back until local data belongs to the signed-in user.
  Stream<User?> get _sessionChanges =>
      _auth.idTokenChanges().asyncMap((user) async {
        await _claimLocalData(user);
        return user;
      });

  @override
  void onInit() {
    super.onInit();
    _user.bindStream(_sessionChanges);
    _authSyncSub = _sessionChanges.listen(_syncUserDirectoryIfNeeded);

    // Set isReady once we get the first value from the stream
    _sessionChanges.first.then((_) {
      _isReady.value = true;
    });

    _user.addListener(notifyListeners);
    _isReady.addListener(notifyListeners);
    // Fix #9: removed listenSignal(_user, ...) — it was syncing Firestore on every
    // auth state event (including token refresh). Explicit calls in
    // signIn/signup/updateDisplayName handle the sync instead.
  }

  @override
  void onClose() {
    _user.removeListener(notifyListeners);
    _isReady.removeListener(notifyListeners);
    _authSyncSub?.cancel();
    super.onClose();
  }

  Stream<User?> get userChanges => _sessionChanges;
  User? get currentUser => _auth.currentUser;
  @override
  String? get currentUserId => currentUser?.uid;

  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      // Sync anonymous user too (though they won't have email)
      if (userCredential.user != null) {
        await _createOrUpdateUserDocument(userCredential.user!);
      }
      return userCredential.user;
    } catch (e) {
      Zap.log('Sign in failed: $e');
      return null;
    }
  }

  Future<User?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      Zap.log('Auth lifecycle: sign-in started');
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Sync user to Firestore on explicit sign in
      if (credential.user != null) {
        await _claimLocalData(credential.user);
        _user.value = credential.user;
        Zap.log('Auth lifecycle: sign-in succeeded');
        unawaited(_createOrUpdateUserDocument(credential.user!).catchError((e) {
          Zap.log('Error syncing user directory after sign in: $e');
        }));
      }
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user document in Firestore
      if (credential.user != null) {
        await _claimLocalData(credential.user);
        _user.value = credential.user;
        unawaited(_createOrUpdateUserDocument(credential.user!).catchError((e) {
          Zap.log('Error syncing user directory after signup: $e');
        }));
      }
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  bool get needsEmailVerification {
    final sessionUser = user;
    return sessionUser != null &&
        !sessionUser.isAnonymous &&
        !sessionUser.emailVerified;
  }

  Future<User?> refreshCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    await user.reload();
    _user.value = _auth.currentUser;
    return _auth.currentUser;
  }

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user is available.');
    }
    if (user.isAnonymous) {
      throw StateError('Anonymous users cannot verify an email address.');
    }
    await user.sendEmailVerification();
  }

  /// Creates or updates the user's directory docs; createdAt is set once.
  Future<void> _createOrUpdateUserDocument(User user) =>
      _writeUserDirectory(_firestore, user);

  Future<void> _syncUserDirectoryIfNeeded(User? user) async {
    if (user == null) {
      _lastSyncedDirectoryKey = null;
      return;
    }

    final key = [
      user.uid,
      user.email ?? '',
      '${user.emailVerified}',
      user.displayName ?? '',
      user.photoURL ?? '',
    ].join('|');
    if (_lastSyncedDirectoryKey == key) {
      return;
    }

    _lastSyncedDirectoryKey = key;
    try {
      await _createOrUpdateUserDocument(user);
    } catch (e) {
      _lastSyncedDirectoryKey = null;
      Zap.log('Error syncing user directory profile: $e');
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(name);
      // Sync to Firestore
      await _createOrUpdateUserDocument(user);
    }
  }

  Future<void> updateProfile(
      {required String displayName, required String photoURL}) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(displayName);
      await user.updatePhotoURL(photoURL);
      await user.reload();
      final updatedUser = _auth.currentUser;
      if (updatedUser != null) {
        _user.value = updatedUser;
        await _createOrUpdateUserDocument(updatedUser);
      }
    }
  }

  static const Duration _signOutCleanupTimeout = Duration(seconds: 5);

  Future<void> signOut() async {
    Zap.log('Auth lifecycle: sign-out started');
    // Fix #7: signal DeviceService to set isOnline=false before disconnecting
    // so friends see the user go offline immediately rather than waiting for
    // the RTDB onDisconnect handler (which only fires on connection loss).
    try {
      if (Zap.isRegistered<DeviceService>()) {
        final devices = Zap.find<DeviceService>();
        // Bounded: offline, these writes may never complete and would
        // otherwise keep the user signed in forever.
        await (() async {
          await devices.goOffline();
          await devices.removeCurrentDevice();
        })()
            .timeout(_signOutCleanupTimeout);
      }
    } catch (e) {
      Zap.log('Error setting offline status: $e');
    }

    final pushRevoked = await _revokePush();

    await _auth.signOut();
    clearCurrentAccountHandleCache();
    _user.value = null;
    // The next user on a shared device inherits nothing.
    await _wipeLocalSession();
    // Written after the wipe, or the wipe would erase it.
    if (!pushRevoked) await NotificationService.queueTokenRevocation();
    Zap.log('Auth lifecycle: sign-out completed');
  }

  /// Clears prefs and caches, secrets, the database, then in-memory services.
  Future<void> _wipeLocalSession() async {
    try {
      await GetStorage().erase();
      // erase() resets consent to unset (= off); Firebase persists its own
      // collection flags natively, so push the reset value to the SDKs too.
      await TelemetryConsent.apply();
    } catch (e) {
      Zap.log('Error clearing local prefs: $e');
    }
    try {
      if (Zap.isRegistered<SecureStorageService>()) {
        await Zap.find<SecureStorageService>().deleteAll();
      }
    } catch (e) {
      Zap.log('Error clearing secrets: $e');
    }
    try {
      if (Zap.isRegistered<AppDatabase>()) {
        await Zap.find<AppDatabase>().clearAll();
      }
    } catch (e) {
      Zap.log('Error clearing local database: $e');
    }
    await AppShellBinding.disposeDependencies();
    await AuthenticatedSessionBinding.disposeDependencies();
    _invalidateSessionProviders();
  }

  /// Stops push for this account on this device: removes the stored token and
  /// invalidates it with Firebase. Returns false when the token may still be
  /// live, so the caller can queue another attempt.
  Future<bool> _revokePush() async {
    // Nothing here can invalidate the token, so queue that for the next run.
    if (!Zap.isRegistered<NotificationService>()) return false;
    final notifications = Zap.find<NotificationService>();
    try {
      await notifications.clearFcmToken().timeout(_signOutCleanupTimeout);
    } catch (e) {
      Zap.log('Error clearing FCM token on logout: $e');
    }
    try {
      return await notifications.revokeToken().timeout(_signOutCleanupTimeout);
    } catch (e) {
      Zap.log('Error revoking FCM token on logout: $e');
      return false;
    } finally {
      notifications.cleanup();
    }
  }
}
