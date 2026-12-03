import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'background_transfer_main.dart';

Future<void> initBackgroundTransferService() async {
  // Raw dart:io Platform access throws under dart2js — guard web first.
  if (kIsWeb || !Platform.isAndroid) return;

  // The plugin does not create the channel it is given; Android rejects a
  // foreground service whose notification has no channel.
  await registerZapNotificationChannels();
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: backgroundTransferMain,
      autoStart: false,
      autoStartOnBoot: false,
      isForegroundMode: true,
      notificationChannelId: ZapNotificationChannels.background,
      initialNotificationTitle: AppCopy.text('ui3ecdc898'),
      initialNotificationContent: AppCopy.text('uid48ce16f'),
      foregroundServiceNotificationId: 99913,
    ),
    iosConfiguration: IosConfiguration(autoStart: false),
  );
}
