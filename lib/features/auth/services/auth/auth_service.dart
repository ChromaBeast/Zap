import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/app_shell/bindings/app_shell_binding.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

class AuthService extends AppResource implements SmartTransferAuthGateway {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  StreamSubscription<User?>? _authSyncSub;
  String? _lastSyncedDirectoryKey;

  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final _user = NullableAppSignal<User>();
  final _isReady = false.signal;

  User? get user => _user.value;
  bool get isReady => _isReady.value;
  bool get hasVerifiedSession {
    final current = user;
    return current != null && !current.isAnonymous && current.emailVerified;
  }

  Stream<User?> get _sessionChanges => _auth.idTokenChanges();

  @override
  void onInit() {
    super.onInit();
    _user.bindStream(_sessionChanges);
    _authSyncSub = _sessionChanges.listen(_syncUserDirectoryIfNeeded);

    // Set isReady once we get the first value from the stream
    _sessionChanges.first.then((_) {
      _isReady.value = true;
    });
    // Fix #9: removed listenSignal(_user, ...) â€” it was syncing Firestore on every
    // auth state event (including token refresh). Explicit calls in
    // signIn/signup/updateDisplayName handle the sync instead.
  }

  @override
  void onClose() {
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
        _user.value = credential.user;
        Zap.log(
          'Auth lifecycle: sign-in succeeded for uid=${credential.user!.uid}',
        );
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

  /// Create or update user document in Firestore user directory.
  /// Fix #9: separates createdAt (only on first write) from updatedAt.
  Future<void> _createOrUpdateUserDocument(User user) async {
    final ref = _firestore.collection('users').doc(user.uid);
    final publicRef = ref.collection('public').doc('profile');
    final snap = await ref.get();
    final existingData = snap.data();
    final visibility =
        (existingData?['visibility'] as String?)?.trim().isNotEmpty == true
            ? (existingData!['visibility'] as String).trim()
            : 'discoverable_by_exact_email';
    final acceptsInvites = existingData?['acceptsInvites'] as bool? ?? true;
    final Map<String, Object?> data = {
      'uid': user.uid,
      'email': user.email,
      'searchableEmail': user.email?.toLowerCase(),
      'displayName': user.displayName ?? '',
      'photoURL': user.photoURL,
      'visibility': visibility,
      'acceptsInvites': acceptsInvites,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (!snap.exists) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    final publicData = {
      'uid': user.uid,
      'email': user.email,
      'searchableEmail': user.email?.toLowerCase(),
      'displayName': user.displayName ?? '',
      'photoURL': user.photoURL,
      'visibility': visibility,
      'acceptsInvites': acceptsInvites,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    final batch = _firestore.batch();
    batch.set(ref, data, SetOptions(merge: true));
    batch.set(publicRef, publicData, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> _syncUserDirectoryIfNeeded(User? user) async {
    if (user == null) {
      _lastSyncedDirectoryKey = null;
      return;
    }

    final key = [
      user.uid,
      user.email ?? '',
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

  Future<void> signOut() async {
    Zap.log('Auth lifecycle: sign-out started');
    // Fix #7: signal DeviceService to set isOnline=false before disconnecting
    // so friends see the user go offline immediately rather than waiting for
    // the RTDB onDisconnect handler (which only fires on connection loss).
    try {
      if (Zap.isRegistered<DeviceService>()) {
        await Zap.find<DeviceService>().goOffline();
        await Zap.find<DeviceService>().removeCurrentDevice();
      }
    } catch (e) {
      Zap.log('Error setting offline status: $e');
    }

    // Clear FCM token from database before signing out
    if (Zap.isRegistered<NotificationService>()) {
      try {
        await Zap.find<NotificationService>().clearFcmToken();
        Zap.find<NotificationService>().cleanup();
      } catch (e) {
        Zap.log('Error clearing FCM token on logout: $e');
      }
    }

    await _auth.signOut();
    _user.value = null;
    await AppShellBinding.disposeDependencies();
    await AuthenticatedSessionBinding.disposeDependencies();
    _invalidateSessionProviders();
    Zap.log('Auth lifecycle: sign-out completed');
  }

  void _invalidateSessionProviders() {
    final ctx = Zap.context;
    if (ctx == null) return;

    final container = ProviderScope.containerOf(ctx, listen: false);

    // Force a clean rebuild of authenticated and shell-scoped providers
    // after explicit Zap dependency teardown during sign-out.
    container.invalidate(appShellServicesProvider);
    container.invalidate(authenticatedSessionServicesProvider);

    container.invalidate(friendsServiceProvider);
    container.invalidate(friendsStateProvider);
    container.invalidate(historyServiceProvider);
    container.invalidate(historyStateProvider);
    container.invalidate(friendShareRuntimeServiceProvider);
    container.invalidate(friendShareWorkflowProvider);
    container.invalidate(remoteShareWorkflowProvider);
    container.invalidate(localShareWorkflowProvider);
    container.invalidate(mainShellStateProvider);
    container.invalidate(smartTransferCoordinatorProvider);
    container.invalidate(transferWorkflowWarmupServiceProvider);
    container.invalidate(profileStateProvider);
    container.invalidate(accountDeletionServiceProvider);
    container.invalidate(userDataExportServiceProvider);
    container.invalidate(profileServicesProvider);

    container.invalidate(webRtcManagerProvider);
    container.invalidate(localNearbyServiceProvider);
    container.invalidate(lanDirectTransportServiceProvider);
    container.invalidate(lanDiscoveryServiceProvider);
    container.invalidate(nearbyNativeTransportServiceProvider);
    container.invalidate(deviceServiceProvider);
    container.invalidate(transferAutomationServiceProvider);
    container.invalidate(transferFeatureFlagsServiceProvider);
    container.invalidate(receivePreferencesServiceProvider);
    container.invalidate(sendTargetPreferencesServiceProvider);
    container.invalidate(sendSchedulePresetServiceProvider);
    container.invalidate(storageHealthServiceProvider);
    container.invalidate(transferRecoveryServiceProvider);
    container.invalidate(transferHistoryMetadataServiceProvider);
    container.invalidate(transferLogFileServiceProvider);
    container.invalidate(transferTelemetryServiceProvider);
    container.invalidate(transferOrchestrationServiceProvider);
    container.invalidate(directTransferServiceProvider);
    container.invalidate(transferTransportOverrideServiceProvider);
    container.invalidate(transferSessionReservationServiceProvider);
    container.invalidate(notificationServiceProvider);
    container.invalidate(systemNoticeServiceProvider);
    container.invalidate(shareServiceProvider);
    container.invalidate(transferSessionServiceProvider);
    container.invalidate(transferRequestServiceProvider);
    container.invalidate(transferProgressServiceProvider);
    container.invalidate(incomingTransferWorkflowServiceProvider);
    container.invalidate(remoteSendWorkflowServiceProvider);
    container.invalidate(qrModuleManagerProvider);
  }
}
