import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../profile_test_support.dart';

class _History extends Fake implements HistoryService {
  final entries = <TransferHistoryTableData>[];
  int clears = 0;
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async =>
      List.of(entries);
  @override
  Future<void> clearHistory() async {
    clears++;
    entries.clear();
  }
}

class _Logs extends Fake implements TransferLogFileService {
  final files = <File>[];
  int flushes = 0;
  int clears = 0;
  bool fail = false;
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  Future<void> flush() async {
    flushes++;
    if (fail) throw StateError('Flush failed');
  }

  @override
  Future<List<File>> getLogFiles() async => files;
  @override
  Future<void> clearLogs() async {
    clears++;
    if (fail) throw StateError('Clear failed');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProfileAuth auth;
  late _History history;
  late ProfileFeatureState state;
  late Directory filesDir;
  final shares = <MethodCall>[];
  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  setUp(() async {
    await Zap.reset();
    auth = ProfileAuth();
    history = _History();
    Zap.put<AuthService>(auth);
    Zap.put<HistoryService>(history);
    state = ProfileFeatureState();
    filesDir = await Directory.systemTemp.createTemp('profile_log_test');
    shares.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      shares.add(call);
      return 'shared';
    });
  });
  tearDown(() async {
    state.onClose();
    await Zap.reset();
    await filesDir.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  TransferHistoryTableData entry(String id, bool sender, int bytes) =>
      TransferHistoryTableData(
          id: id,
          fileName: '$id.txt',
          fileSize: bytes,
          userOrDeviceName: 'Peer',
          isSender: sender,
          timestamp: DateTime(2026),
          status: 'completed');

  test('stats total sent/received sizes and clearing reloads empty history',
      () async {
    history.entries
        .addAll([entry('sent', true, 200), entry('received', false, 300)]);
    await state.loadStats();
    expect((
      state.totalFiles.value,
      state.totalBytesSent.value,
      state.totalBytesReceived.value,
      state.totalBytes
    ), (
      2,
      200,
      300,
      500
    ));
    expect(state.friendCount, 0);
    expect(state.deviceCount, 0);
    final devices = ProfileDevices();
    devices.myDevices.add(DeviceModel(
        id: 'other',
        name: 'Phone',
        os: 'ios',
        lastSeen: DateTime.now(),
        isOnline: false));
    Zap.put<DeviceService>(devices);
    Zap.put<FriendsService>(ProfileFriends());
    expect(state.deviceCount, 1);
    expect(state.friendCount, 0);
    await state.clearHistory();
    expect(history.clears, 1);
    expect((state.totalFiles.value, state.totalBytes), (0, 0));
  });

  test('initialization loads package version and stats', () async {
    PackageInfo.setMockInitialValues(
        appName: 'Zap',
        packageName: 'app.zap',
        version: '2.3.4',
        buildNumber: '99',
        buildSignature: 'test');
    state.onInit();
    await Future<void>.delayed(Duration.zero);
    expect(state.appVersion.value, '2.3.4');
  });

  test(
      'name updates trim input, reject blanks, and clear busy state after failure',
      () async {
    await state.updateDisplayName('  ');
    expect(auth.names, isEmpty);
    auth.pending = Completer<void>();
    final update = state.updateDisplayName('  New name  ');
    expect(state.isUpdatingName.value, isTrue);
    auth.pending!.complete();
    await update;
    expect(auth.names, ['New name']);
    expect(state.isUpdatingName.value, isFalse);
    auth.fail = true;
    await state.updateDisplayName('Another');
    expect(state.isUpdatingName.value, isFalse);
  });

  test(
      'log sharing filters missing/empty files and labels current/rotated logs',
      () async {
    await state.sendLogs();
    expect(shares, isEmpty);
    final logs = _Logs();
    Zap.put<TransferLogFileService>(logs);
    await state.sendLogs();
    final empty = File('${filesDir.path}/empty.txt')..writeAsStringSync('');
    logs.files.addAll([File('${filesDir.path}/missing'), empty]);
    await state.sendLogs();
    expect(shares, isEmpty);
    final current = File('${filesDir.path}/log.txt')
      ..writeAsStringSync('current');
    final rotated = File('${filesDir.path}/log.1.txt')
      ..writeAsStringSync('rotated');
    logs.files.addAll([current, rotated]);
    await state.sendLogs();
    expect(logs.flushes, 3);
    expect(shares, hasLength(1));
    expect(shares.single.arguments,
        containsPair('paths', [current.path, rotated.path]));
    expect(shares.single.arguments, containsPair('text', 'Zap transfer logs'));
    logs.fail = true;
    await state.sendLogs();
    expect(shares, hasLength(1));
  });

  test('clear logs delegates to service and handles missing/failing service',
      () async {
    await state.clearLogs();
    final logs = _Logs();
    Zap.put<TransferLogFileService>(logs);
    await state.clearLogs();
    expect(logs.clears, 1);
    logs.fail = true;
    await state.clearLogs();
    expect(logs.clears, 2);
  });
}
