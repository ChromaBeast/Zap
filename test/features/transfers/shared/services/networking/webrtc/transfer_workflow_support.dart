import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_incoming_approvals.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import 'peer_test_support.dart';

class RecordingTransferHistory extends Fake implements HistoryService {
  final rows = <TransferHistoryTableCompanion>[];
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    rows.add(entry);
  }
}

class TransferHarness {
  TransferHarness({TransferCancelRouter? cancelRouter})
      : peerHarness = PeerHarness(cancelRouter: cancelRouter);

  final PeerHarness peerHarness;
  final history = RecordingTransferHistory();
  late Directory directory;
  late ReceivePreferencesService preferences;
  late RecordingChannel channel;
  WebRTCManager get manager => peerHarness.manager;

  Future<void> init({String? targetUserId}) async {
    final storage = await initTestStorage('webrtc_transfer_workflow');
    await GetStorage.init();
    directory = await Directory.systemTemp.createTemp('zap_receive_workflow');
    preferences = ReceivePreferencesService(storage: storage);
    preferences.updateDefaults(
      destinationDirectory: directory.path,
      autoOpenOnReceive: false,
    );
    Zap.put<ReceivePreferencesService>(preferences);
    Zap.put<HistoryService>(history);
    channel = (await peerHarness.connect(targetUserId: targetUserId)).channel;
    channel.open();
  }

  List<Map<String, dynamic>> get controlMessages => channel.sent
      .where((message) => !message.isBinary)
      .map((message) => Map<String, dynamic>.from(jsonDecode(message.text)))
      .toList();

  /// Waits by wall-clock time, not a poll count: on a loaded CI runner the
  /// receiver's hashing and file moves can take longer than 2s. A message
  /// that arrives returns at once, so this only slows real failures.
  Future<Map<String, dynamic>> waitForMessage(String type,
      {Duration timeout = const Duration(seconds: 15)}) async {
    final clock = Stopwatch()..start();
    while (true) {
      final matching =
          controlMessages.where((message) => message['type'] == type);
      if (matching.isNotEmpty) return matching.last;
      if (clock.elapsed >= timeout) break;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail(
        'No $type message; events: ${manager.debugEvents.map((e) => e.stage)}');
  }

  Future<void> dispose() async {
    peerHarness.dispose();
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  void plan(
      {DuplicateNamePolicy policy = DuplicateNamePolicy.rename,
      String? relativePath,
      String? checksum,
      int size = 3,
      String name = 'file.txt'}) {
    // A plan stands for the user's Accept, which also approves the file.
    manager.approveIncomingFiles(
        [ApprovedIncomingFile(fileName: name, size: size, transferId: 'file')]);
    preferences.setPendingPlan(PendingReceivePlan(
      destinationDirectory: directory.path,
      duplicatePolicy: policy,
      files: [
        ReceiveFilePlan(
            fileName: name,
            size: size,
            transferId: 'file',
            relativePath: relativePath,
            sha256: checksum)
      ],
    ));
  }

  void metadata({int size = 3, String? checksum, bool compressed = false}) {
    channel.receive({
      'type': 'metadata',
      'id': 'file',
      'name': 'file.txt',
      'size': size,
      'compressed': compressed,
      if (checksum != null) 'sha256': checksum
    });
  }
}
