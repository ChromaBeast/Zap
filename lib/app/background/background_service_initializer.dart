import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_background_service/flutter_background_service.dart';
import 'background_transfer_main.dart';

Future<void> initBackgroundTransferService() async {
  // Raw dart:io Platform access throws under dart2js — guard web first.
  if (kIsWeb || !Platform.isAndroid) return;

  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: backgroundTransferMain,
      autoStart: false,
      autoStartOnBoot: false,
      isForegroundMode: true,
      notificationChannelId: 'zap_bg_transfer',
      initialNotificationTitle: AppCopy.text('ui5353e207'),
      initialNotificationContent: AppCopy.text('uid48ce16f'),
      foregroundServiceNotificationId: 99913,
    ),
    iosConfiguration: IosConfiguration(autoStart: false),
  );
}
