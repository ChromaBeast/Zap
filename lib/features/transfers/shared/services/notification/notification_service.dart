import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform, visibleForTesting;
import 'package:flutter/widgets.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/routes/app_shell_navigation.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/utils/asset_directory.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/firebase_options.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/background/background_transfer_job_store.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

part 'service/notification_service_init.dart';
part 'service/notification_service_token.dart';
part 'service/notification_service_display.dart';
part 'service/notification_service_display_models_base.dart';
part 'service/notification_service_stage_inferrer.dart';
part 'service/notification_service_display_models.dart';
part 'service/notification_service_transfer_notifications.dart';
part 'service/notification_service_transfer_wrappers.dart';
part 'service/notification_service_transfer_animation.dart';
part 'service/notification_service_live_updates.dart';
part 'service/notification_service_transfer_request_actions.dart';
part 'service/notification_transfer_actions.dart';
part 'service/notification_service_message_data.dart';
part 'service/notification_service_icon_factory.dart';
part 'service/notification_service_permissions.dart';
part 'models/notification_preferences.dart';
part 'models/live_transfer_notification_payload.dart';
part 'service/notification_service_preferences.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kIsWeb) return;

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final localNotifications = FlutterLocalNotificationsPlugin();
  const initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('ic_zap_notification'),
    iOS: DarwinInitializationSettings(),
  );
  await localNotifications.initialize(settings: initializationSettings);

  final payload = NotificationPayload.tryParse(message.data);
  final preferences = _readNotificationPreferencesSafely();
  if (!_shouldDisplayNotificationPayload(payload, preferences)) {
    return;
  }
  final isTransferRequest = payload is TransferRequestNotificationPayload;
  final resolvedNotification = _resolveNotificationPresentation(
    message: message,
    payload: payload,
  );

  final androidDetails = isTransferRequest
      ? await _buildTransferRequestAndroidDetails(includeActions: true)
      : await _buildDefaultAndroidMessageDetails();

  final platformDetails = NotificationDetails(
    android: androidDetails,
    iOS: isTransferRequest
        ? const DarwinNotificationDetails(
            categoryIdentifier: NotificationService.transferRequestCategoryId,
          )
        : null,
  );

  // Derive the notification ID using the same key format used by the foreground
  // service (_transferRequestKey / _notificationIdForKey) so that
  // _cancelNotificationKey in the foreground can dismiss this notification.
  final String notificationKey;
  if (payload is TransferRequestNotificationPayload &&
      payload.requestId != null &&
      payload.requestId!.trim().isNotEmpty) {
    notificationKey = 'transfer_request:${payload.requestId!.trim()}';
  } else if (payload is TransferRequestNotificationPayload) {
    final senderId = (payload.senderId ?? 'unknown').trim().toLowerCase();
    final fileName = payload.filename.trim().toLowerCase();
    notificationKey = 'transfer_request:$senderId:$fileName';
  } else {
    notificationKey =
        'fcm:${message.messageId ?? DateTime.now().millisecondsSinceEpoch}';
  }
  final notificationId = notificationKey.hashCode & 0x7fffffff;

  await localNotifications.show(
    id: notificationId,
    title: resolvedNotification.title,
    body: resolvedNotification.body,
    notificationDetails: platformDetails,
    payload: jsonEncode(message.data),
  );
}

@pragma('vm:entry-point')
Future<void> _notificationBackgroundTapHandler(
  NotificationResponse details,
) async {
  if (kIsWeb) return;
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await _handleNotificationBackgroundAction(details);
}

class NotificationService extends AppResource {
  static const String acceptTransferActionId = 'accept_transfer_request';
  static const String declineTransferActionId = 'decline_transfer_request';
  static const String transferRequestCategoryId = 'transfer_request_actions';

  static bool _backgroundHandlerRegistered = false;

  final FirebaseMessaging? _fcm;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final Stream<RemoteMessage> _foregroundMessages;
  final Stream<RemoteMessage> _openedAppMessages;
  final Stream<String> _tokenRefreshes;
  final Future<RemoteMessage?> Function()? _initialMessageProvider;
  final Future<String?> Function()? _tokenProvider;
  final void Function(Future<void> Function(RemoteMessage))
      _backgroundMessageRegistrar;
  final void Function(String token)? _tokenSyncOverride;
  final bool _skipPlatformInitializationForTesting;

  /// Cached token to prevent redundant database writes
  String? _cachedToken;
  bool _isInitialized = false;
  Future<NotificationService>? _initializing;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<RemoteMessage>? _openedAppMessageSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;
  final Map<String, int> _notificationIdsByKey = {};
  final Set<String> _pendingTransferRequestKeys = <String>{};
  final Map<String, DateTime> _suppressedTransferRequestUi =
      <String, DateTime>{};
  final Map<String, DateTime> _recentTransferRequestPayloads =
      <String, DateTime>{};
  final Map<String, _TransferNotificationState> _transferNotificationsById =
      <String, _TransferNotificationState>{};
  final Map<String, Timer> _transferNotificationAnimationTimers =
      <String, Timer>{};
  final Map<String, int> _lastTransferNotificationPostTimeMs =
      <String, int>{};
  _LiveUpdateCapability _liveUpdateCapability = _LiveUpdateCapability.unknown;

  static NotificationService get to => Zap.find<NotificationService>();

  NotificationService({
    GetStorage? storage,
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? localNotifications,
    Stream<RemoteMessage>? foregroundMessages,
    Stream<RemoteMessage>? openedAppMessages,
    Stream<String>? tokenRefreshes,
    Future<RemoteMessage?> Function()? initialMessageProvider,
    Future<String?> Function()? tokenProvider,
    void Function(Future<void> Function(RemoteMessage))?
        backgroundMessageRegistrar,
    void Function(String token)? tokenSyncOverride,
    bool skipPlatformInitializationForTesting = false,
  })  : _storage = storage ?? GetStorage(),
        _fcm = messaging ??
            (skipPlatformInitializationForTesting
                ? null
                : FirebaseMessaging.instance),
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin(),
        _foregroundMessages = foregroundMessages ??
            (skipPlatformInitializationForTesting
                ? const Stream<RemoteMessage>.empty()
                : FirebaseMessaging.onMessage),
        _openedAppMessages = openedAppMessages ??
            (skipPlatformInitializationForTesting
                ? const Stream<RemoteMessage>.empty()
                : FirebaseMessaging.onMessageOpenedApp),
        _tokenRefreshes = tokenRefreshes ??
            (skipPlatformInitializationForTesting
                ? const Stream<String>.empty()
                : (messaging ?? FirebaseMessaging.instance).onTokenRefresh),
        _initialMessageProvider = initialMessageProvider,
        _tokenProvider = tokenProvider,
        _backgroundMessageRegistrar = backgroundMessageRegistrar ??
            (skipPlatformInitializationForTesting
                ? (_) async {}
                : FirebaseMessaging.onBackgroundMessage),
        _tokenSyncOverride = tokenSyncOverride,
        _skipPlatformInitializationForTesting =
            skipPlatformInitializationForTesting;

  final GetStorage _storage;

  void _disposeTransferNotificationAnimations() {
    for (final timer in _transferNotificationAnimationTimers.values) {
      timer.cancel();
    }
    _transferNotificationAnimationTimers.clear();
  }

  void _cancelMessageSubscriptions() {
    unawaited(_foregroundMessageSubscription?.cancel());
    unawaited(_openedAppMessageSubscription?.cancel());
    unawaited(_tokenRefreshSubscription?.cancel());
    _foregroundMessageSubscription = null;
    _openedAppMessageSubscription = null;
    _tokenRefreshSubscription = null;
  }

  void _syncToken(String token) {
    final tokenSyncOverride = _tokenSyncOverride;
    if (tokenSyncOverride != null) {
      tokenSyncOverride(token);
      return;
    }
    _syncTokenToDatabase(token);
  }

  @visibleForTesting
  static void resetLifecycleForTesting() {
    _backgroundHandlerRegistered = false;
  }

  /// Cleanup method to be called on logout
  void cleanup() {
    _cancelMessageSubscriptions();
    _isInitialized = false;
    _initializing = null;
    _cachedToken = null;
    _notificationIdsByKey.clear();
    _pendingTransferRequestKeys.clear();
    _suppressedTransferRequestUi.clear();
    _recentTransferRequestPayloads.clear();
    _disposeTransferNotificationAnimations();
    _transferNotificationsById.clear();
    _lastTransferNotificationPostTimeMs.clear();
    _liveUpdateCapability = _LiveUpdateCapability.unknown;
    Zap.log('NotificationService: Cleaned up');
  }

  @override
  void onClose() {
    _cancelMessageSubscriptions();
    _isInitialized = false;
    _initializing = null;
    _disposeTransferNotificationAnimations();
    _transferNotificationsById.clear();
    _lastTransferNotificationPostTimeMs.clear();
    // Keep in sync with cleanup() â clear all session-scoped tracking maps so
    // a re-created service instance doesn't inherit stale state.
    _notificationIdsByKey.clear();
    _pendingTransferRequestKeys.clear();
    _suppressedTransferRequestUi.clear();
    _recentTransferRequestPayloads.clear();
    super.onClose();
  }
}
