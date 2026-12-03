part of '../notification_service.dart';

/// Android notification channels, one per user-facing purpose so people can
/// silence progress without missing requests. Ids are stable once shipped:
/// Android keeps a channel's importance forever, so changing behaviour means
/// a new id plus an entry in [legacy].
abstract final class ZapNotificationChannels {
  static const String requests = 'zap_transfer_requests';
  static const String progress = 'zap_transfer_progress';
  static const String results = 'zap_transfer_results';
  static const String live = 'zap_transfer_live';
  static const String background = 'zap_background';
  static const String updates = 'zap_updates';

  /// Channels from earlier builds, removed so Settings shows only live ones.
  static const List<String> legacy = <String>[
    'zap_transfers',
    'zap_transfers_live',
    'zap_transfers_foreground',
    'zap_bg_transfer',
    'zap_messages',
  ];

  /// Bundles finished-transfer notifications under one summary.
  static const String resultsGroupKey = 'com.sheersh.zap.TRANSFER_RESULTS';
}

/// iOS thread ids group notifications like Android channels/groups do.
const String _darwinRequestsThread = 'zap.transfer_requests';
const String _darwinTransfersThread = 'zap.transfers';

/// Contrast-safe brand blue used to tint the small icon and app name.
const ui.Color _notificationAccent = ui.Color(0xFF2563EB);
const ui.Color _notificationErrorAccent = ui.Color(0xFFB91C1C);

List<AndroidNotificationChannel> _zapAndroidChannels() {
  return <AndroidNotificationChannel>[
    AndroidNotificationChannel(
      ZapNotificationChannels.requests,
      AppCopy.text('uic07e2bc4'),
      description: AppCopy.text('ui4d2c3701'),
      importance: Importance.high,
    ),
    AndroidNotificationChannel(
      ZapNotificationChannels.progress,
      AppCopy.text('ui84605b6d'),
      description: AppCopy.text('ui5be345b4'),
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
      showBadge: false,
    ),
    AndroidNotificationChannel(
      ZapNotificationChannels.results,
      AppCopy.text('ui1d2c3b8b'),
      description: AppCopy.text('uif92c11a3'),
    ),
    AndroidNotificationChannel(
      ZapNotificationChannels.live,
      AppCopy.text('uiae17e2d0'),
      description: AppCopy.text('ui9d70a4'),
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
      showBadge: false,
    ),
    AndroidNotificationChannel(
      ZapNotificationChannels.background,
      AppCopy.text('ui4f5a851d'),
      description: AppCopy.text('ui8cc7feb0'),
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
      showBadge: false,
    ),
    AndroidNotificationChannel(
      ZapNotificationChannels.updates,
      AppCopy.text('ui682e977'),
      description: AppCopy.text('uid5e1cfac'),
    ),
  ];
}

/// Creates (or renames, after a language change) every Zap channel and removes
/// legacy ones. Safe to call from any isolate; a no-op off Android.
Future<void> registerZapNotificationChannels([
  FlutterLocalNotificationsPlugin? plugin,
]) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  final android = (plugin ?? FlutterLocalNotificationsPlugin())
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  if (android == null) return;
  for (final channel in _zapAndroidChannels()) {
    try {
      await android.createNotificationChannel(channel);
    } catch (error) {
      Zap.log('NotificationService: channel ${channel.id} failed: $error');
    }
  }
  for (final channelId in ZapNotificationChannels.legacy) {
    try {
      await android.deleteNotificationChannel(channelId: channelId);
    } catch (error) {
      // A running foreground service still owns this channel; retry next run.
      Zap.log('NotificationService: kept legacy channel $channelId: $error');
    }
  }
}

/// Reads the saved app language for isolates that start without LocaleService
/// (FCM background handler, notification actions).
Future<void> _loadNotificationLanguage() async {
  try {
    await GetStorage.init();
    final saved = GetStorage().read<String>('app.locale')?.trim();
    final code = saved != null && saved.isNotEmpty
        ? saved.split(RegExp('[-_]')).first
        : ui.PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales
        .any((locale) => locale.languageCode == code);
    AppCopy.language = supported ? code : 'en';
  } catch (error) {
    Zap.log('NotificationService: language unavailable: $error');
  }
}

String _formatNotificationPercent(double progress) {
  final value = progress.clamp(0.0, 1.0);
  try {
    return NumberFormat.percentPattern(AppCopy.language).format(value);
  } catch (_) {
    return '${(value * 100).round()}%';
  }
}
