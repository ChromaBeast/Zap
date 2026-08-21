import 'dart:async';
import 'dart:io';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'background_transfer_main.dart';

Future<void> initBackgroundTransferService() async {
  if (!Platform.isAndroid) return;

  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: backgroundTransferMain,
      autoStart: false,
      autoStartOnBoot: false,
      isForegroundMode: true,
      notificationChannelId: 'zap_bg_transfer',
      initialNotificationTitle: 'Zap Transfer',
      initialNotificationContent: 'Preparing to receive…',
      foregroundServiceNotificationId: 99913,
    ),
    iosConfiguration: IosConfiguration(autoStart: false),
  );
}
