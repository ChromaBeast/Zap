import 'package:zap/l10n/app_copy.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:zap/app/bootstrap/firebase_emulator.dart';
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
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

part 'service/notification_service_init.dart';
part 'service/notification_service_init_darwin.dart';
part 'service/notification_service_channels.dart';
part 'service/notification_service_token.dart';
part 'service/notification_service_display.dart';
part 'service/notification_service_display_models_base.dart';
part 'service/notification_service_display_models.dart';
part 'service/notification_service_desktop.dart';
part 'service/notification_service_transfer_notifications.dart';
part 'service/notification_service_transfer_wrappers.dart';
part 'service/notification_service_android_details.dart';
part 'service/notification_service_live_updates.dart';
part 'service/notification_service_transfer_request_actions.dart';
part 'service/notification_transfer_actions.dart';
part 'service/notification_service_message_data.dart';
part 'service/notification_service_icon_factory.dart';
part 'models/notification_preferences.dart';
part 'service/notification_service_preferences.dart';
part 'service/notification_service_background_handler.dart';
part 'service/notification_service_cleanup.dart';
part 'service/notification_service_account_guard.dart';

class NotificationService extends AppResource {
  static const String acceptTransferActionId = 'accept_transfer_request';
  static const String declineTransferActionId = 'decline_transfer_request';
  static const String cancelTransferActionId = 'cancel_transfer_action';
  static const String openFileActionId = 'open_file_action';
  static const String transferRequestCategoryId = 'transfer_request_actions';
  static const String transferActivityCategoryId = 'transfer_activity_actions';
  static const String transferCompletedCategoryId =
      'transfer_completed_actions';

  static const String _tokenRevocationKey = 'push.token_revocation_pending';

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

  /// Raised by [cleanup], so request UI still waiting to show is dropped when
  /// the session it belongs to ends.
  int _requestUiGeneration = 0;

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
  final Map<String, Timer> _transferProgressFlushTimers = <String, Timer>{};
  final Map<String, Timer> _autoDismissTimers = <String, Timer>{};
  final Map<String, LocalNotification> _desktopNotificationsById =
      <String, LocalNotification>{};
  final Set<String> _activeLiveTransferIds = <String>{};
  final Map<String, int> _lastTransferNotificationPostTimeMs = <String, int>{};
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
    TransferCancelRouter? cancelRouter,
  })  : _storage = storage ?? GetStorage(),
        _cancelRouter = cancelRouter,
        _fcm = messaging ??
            (skipPlatformInitializationForTesting || kIsWeb
                ? null
                : FirebaseMessaging.instance),
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin(),
        _foregroundMessages = foregroundMessages ??
            (skipPlatformInitializationForTesting || kIsWeb
                ? const Stream<RemoteMessage>.empty()
                : FirebaseMessaging.onMessage),
        _openedAppMessages = openedAppMessages ??
            (skipPlatformInitializationForTesting || kIsWeb
                ? const Stream<RemoteMessage>.empty()
                : FirebaseMessaging.onMessageOpenedApp),
        _tokenRefreshes = tokenRefreshes ??
            (skipPlatformInitializationForTesting || kIsWeb
                ? const Stream<String>.empty()
                // TODO: migrate to onRegistered (FID-based) together with the
                // cloud function that sends by token.
                // ignore: deprecated_member_use
                : (messaging ?? FirebaseMessaging.instance).onTokenRefresh),
        _initialMessageProvider = initialMessageProvider,
        _tokenProvider = tokenProvider,
        _backgroundMessageRegistrar = backgroundMessageRegistrar ??
            (skipPlatformInitializationForTesting || kIsWeb
                ? (_) async {}
                : FirebaseMessaging.onBackgroundMessage),
        _tokenSyncOverride = tokenSyncOverride,
        _skipPlatformInitializationForTesting =
            skipPlatformInitializationForTesting;

  final GetStorage _storage;

  /// Routes the Cancel action on a progress notification to the transport
  /// that owns the transfer.
  final TransferCancelRouter? _cancelRouter;

  /// Remembers that a sign-out could not invalidate the push token, so the
  /// next [getToken] replaces it before another account registers it.
  static Future<void> queueTokenRevocation() =>
      GetStorage().write(_tokenRevocationKey, true);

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

  @visibleForTesting
  Future<void> handleNotificationResponseForTesting(
          NotificationResponse details) =>
      _handleNotificationResponse(details);

  @visibleForTesting
  static int deterministicNotificationId(String key) =>
      _deterministicNotificationId(key);

  @override
  void onClose() {
    cleanup();
    super.onClose();
  }
}
