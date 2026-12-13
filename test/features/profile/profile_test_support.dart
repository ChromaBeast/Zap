import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

Future<void> mountProfile(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    navigatorKey: appRootNavigatorKey,
    home: Scaffold(body: child),
  ));
  await tester.pumpAndSettle();
}

/// Mounts [child] in a ProviderScope with a 24-hour clock so times read as "22:00".
Future<void> mountSheet(WidgetTester tester, Widget child,
    {ThemeData? theme}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
    navigatorKey: appRootNavigatorKey,
    theme: theme,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
    home: Scaffold(body: child),
  )));
  await tester.pumpAndSettle();
}

Future<void> tapProfile(WidgetTester tester, String label) async {
  final finder = find.text(label).last;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

class ProfileAuth extends Fake implements AuthService {
  final User profileUser = ProfileUser();
  final updates = <(String, String)>[];
  final names = <String>[];
  bool fail = false;
  Completer<void>? pending;
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  User? get currentUser => profileUser;
  @override
  Future<void> updateProfile(
      {required String displayName, required String photoURL}) async {
    updates.add((displayName, photoURL));
    await pending?.future;
    if (fail) throw StateError('Update rejected');
  }

  @override
  Future<void> updateDisplayName(String name) async {
    names.add(name);
    await pending?.future;
    if (fail) throw StateError('Update rejected');
  }
}

class ProfileUser extends Fake implements User {
  @override
  String get displayName => 'Sheersh';
}

class ProfileHandles extends Fake implements AccountHandleService {
  String? handle = 'existing_handle';
  final claims = <String>[];
  bool fail = false;
  @override
  Future<String?> currentHandle() async => handle;
  @override
  Future<bool> isAvailable(String handle) async => true;
  @override
  Future<String> claim(
      {required String handle,
      String? displayName,
      bool? handleSearchEnabled}) async {
    claims.add(handle);
    if (fail) throw StateError('Handle taken');
    return this.handle = handle;
  }
}

class ProfileFriends extends Fake implements FriendsService {
  @override
  final friends = <Friend>[].signal;
  @override
  void onInit() {}
  @override
  void onClose() => friends.dispose();
}

class ProfileDevices extends Fake implements DeviceService {
  @override
  final myDevices = <DeviceModel>[].signal;
  @override
  void onInit() {}
  @override
  void onClose() => myDevices.dispose();
}

class ProfilePermissions extends Fake implements PermissionService {
  NotificationPermissionState state = NotificationPermissionState.granted;
  int settingsCalls = 0;
  bool grantPermission = true;
  @override
  Future<bool> requestNotificationPermission() async {
    if (grantPermission) state = NotificationPermissionState.granted;
    return grantPermission;
  }

  int reads = 0;
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  Future<NotificationPermissionState> getNotificationPermissionState() async {
    reads++;
    return state;
  }

  @override
  Future<bool> openSystemSettings() async {
    settingsCalls++;
    return true;
  }
}

class ProfileNotificationStorage extends Fake implements GetStorage {
  final values = <String, dynamic>{};
  final writes = <String>[];
  bool fail = false;
  Completer<void>? pending;
  @override
  T? read<T>(String key) => values[key] as T?;
  @override
  Future<void> write(String key, dynamic value) async {
    await pending?.future;
    if (fail) throw StateError('Preferences rejected');
    writes.add(key);
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async => values.remove(key);
}

class ProfileMessaging extends Fake implements FirebaseMessaging {
  int refreshes = 0;
  @override
  Future<String?> getToken(
      {String? vapidKey, String? serviceWorkerScriptPath}) async {
    refreshes++;
    return 'profile_test_token';
  }
}

class ProfileNotifications extends NotificationService {
  ProfileNotifications(this.testStorage, this.testMessaging)
      : super(
            storage: testStorage,
            messaging: testMessaging,
            skipPlatformInitializationForTesting: true,
            tokenSyncOverride: (_) {});
  final ProfileNotificationStorage testStorage;
  final ProfileMessaging testMessaging;
}
