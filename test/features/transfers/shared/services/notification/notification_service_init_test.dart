import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

import '../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late StreamController<RemoteMessage> foregroundMessages;
  late StreamController<RemoteMessage> openedAppMessages;
  late StreamController<String> tokenRefreshes;
  late List<String> syncedTokens;
  late int foregroundListenCount;
  late int openedAppListenCount;
  late int tokenRefreshListenCount;
  late int backgroundRegistrations;

  setUp(() async {
    storage = await initTestStorage('notification_service_init_test');
    foregroundListenCount = 0;
    openedAppListenCount = 0;
    tokenRefreshListenCount = 0;
    backgroundRegistrations = 0;
    syncedTokens = <String>[];
    NotificationService.resetLifecycleForTesting();

    foregroundMessages = StreamController<RemoteMessage>.broadcast(
      onListen: () => foregroundListenCount++,
    );
    openedAppMessages = StreamController<RemoteMessage>.broadcast(
      onListen: () => openedAppListenCount++,
    );
    tokenRefreshes = StreamController<String>.broadcast(
      onListen: () => tokenRefreshListenCount++,
    );
  });

  tearDown(() async {
    await foregroundMessages.close();
    await openedAppMessages.close();
    await tokenRefreshes.close();
  });

  NotificationService createService({String? currentToken = 'initial-token'}) {
    return NotificationService(
      storage: storage,
      foregroundMessages: foregroundMessages.stream,
      openedAppMessages: openedAppMessages.stream,
      tokenRefreshes: tokenRefreshes.stream,
      initialMessageProvider: () async => null,
      tokenProvider: () async => currentToken,
      backgroundMessageRegistrar: (_) => backgroundRegistrations++,
      tokenSyncOverride: syncedTokens.add,
      skipPlatformInitializationForTesting: true,
    );
  }

  test('Mac initialization does not register APNs/FCM listeners', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });
    final service = createService();
    addTearDown(service.cleanup);
    await service.init();
    expect(foregroundListenCount, 0);
    expect(openedAppListenCount, 0);
    expect(tokenRefreshListenCount, 0);
    expect(backgroundRegistrations, 0);
    expect(syncedTokens, isEmpty);
  });

  test('init called twice registers each listener once', () async {
    final service = createService();

    await service.init();
    await service.init();

    expect(foregroundListenCount, 1);
    expect(openedAppListenCount, 1);
    expect(tokenRefreshListenCount, 1);
    expect(backgroundRegistrations, 1);
    expect(syncedTokens, <String>['initial-token']);
  });

  test('cleanup cancels subscriptions and allows clean re-init', () async {
    final service = createService();

    await service.init();
    service.cleanup();
    await Future<void>.delayed(Duration.zero);

    expect(foregroundMessages.hasListener, isFalse);
    expect(openedAppMessages.hasListener, isFalse);
    expect(tokenRefreshes.hasListener, isFalse);

    await service.init();

    expect(foregroundListenCount, 2);
    expect(openedAppListenCount, 2);
    expect(tokenRefreshListenCount, 2);
    expect(backgroundRegistrations, 1);
  });

  test('token refresh after cleanup does not sync stale tokens', () async {
    final service = createService();

    await service.init();
    service.cleanup();
    await Future<void>.delayed(Duration.zero);
    tokenRefreshes.add('stale-token');
    await Future<void>.delayed(Duration.zero);

    expect(syncedTokens, <String>['initial-token']);
  });
}
