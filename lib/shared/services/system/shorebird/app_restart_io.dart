// ignore_for_file: avoid_print

import 'package:flutter/services.dart';

Future<bool> relaunchCurrentApplication() async {
  try {
    const platform = MethodChannel('com.example.zap/app_restart');
    final result = await platform.invokeMethod<bool>('relaunchApp') ?? false;
    return result;
  } on PlatformException {
    return false;
  }
}
