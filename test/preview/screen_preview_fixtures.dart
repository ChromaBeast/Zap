import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_test/flutter_test.dart' show Fake;
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';

import '../features/app_shell/screens/main_screen_rendering_test.dart';

/// Sample data matching the Figma frames, so the previews show the same
/// states the designs do (Sanya, Aditi, the 48-transfer history, ...).
class _FakeAccountDeletion extends Fake
    with ListenableFake
    implements AccountDeletionService {}

class PreviewHistoryService extends FakeHistoryService {
  @override
  Future<List<TransferHistoryTableData>> getHistory({int? limit}) async =>
      previewHistory();
}

class PreviewUser extends FakeUser {
  @override
  String get displayName => 'Sheersh Jaiswal';
  @override
  String get email => 'sheersh@zap.app';
}

class PreviewAuth extends FakeAuthService {
  @override
  fb.User? get currentUser => PreviewUser();
  @override
  fb.User? get user => PreviewUser();
}

class PreviewHistoryState extends HistoryFeatureState {
  @override
  void onInit() {}
  @override
  void onClose() {}

  // The designs show a 48-transfer history; only the visible rows are real.
  @override
  HistoryAnalyticsSnapshot get analytics => const HistoryAnalyticsSnapshot(
        total: 48,
        sentCount: 31,
        receivedCount: 17,
        totalBytes: 13314398617,
        successCount: 44,
        failureCount: 2,
        trendDeltaCount: 4,
        trendPercent: 9.0,
      );
}

List<TransferHistoryTableData> previewHistory() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 9);
  TransferHistoryTableData row(String name, int size, bool sent, String who,
          String status, DateTime at) =>
      TransferHistoryTableData(
        id: 'p-$name',
        fileName: name,
        fileSize: size,
        filePath: '/missing/$name',
        timestamp: at,
        isSender: sent,
        userOrDeviceName: who,
        status: status,
      );
  return [
    row('Design review final.mp4', 1181116006, true, "Aditi's MacBook",
        'completed', today.add(const Duration(minutes: 41))),
    row('12 files', 50331648, false, 'Sanya Joshi', 'completed',
        today.add(const Duration(minutes: 20))),
    row('Q3-report.pdf', 880640, true, 'Studio PC', 'failed',
        today.add(const Duration(minutes: -30))),
    row('IMG_2041.HEIC', 4404019, false, 'Sanya Joshi', 'completed',
        today.add(const Duration(days: -1, hours: 9))),
    row('voice-note.m4a', 2202009, true, 'Rohan Mehta', 'cancelled',
        today.add(const Duration(days: -1, hours: 5))),
  ];
}

Friend _friend(String id, String name, String handle, {bool online = false}) =>
    Friend(
      id: id,
      userId: 'test-user-uid',
      friendUserId: 'uid-$id',
      friendEmail: '$handle@zap.app',
      friendDisplayName: name,
      addedAt: DateTime(2026, 3, 1),
      isOnline: online,
    );

FriendRequest _request(String id, String name, {bool incoming = true}) =>
    FriendRequest(
      id: id,
      fromUserId: incoming ? 'uid-$id' : 'test-user-uid',
      fromEmail: incoming ? '$id@zap.app' : 'sheersh@zap.app',
      fromDisplayName: incoming ? name : 'Sheersh Jaiswal',
      toUserId: incoming ? 'test-user-uid' : 'uid-$id',
      toEmail: incoming ? 'sheersh@zap.app' : '$id@zap.app',
      toDisplayName: incoming ? 'Sheersh Jaiswal' : name,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    );

DeviceModel _device(String id, String name, String os, bool online) =>
    DeviceModel(
      id: id,
      name: name,
      os: os,
      lastSeen: DateTime.now(),
      isOnline: online,
      ipAddress: '192.168.1.${id.length + 20}',
      localNetworkPrefix: '192.168.1',
      lanDirectEnabled: online,
      lanDirectPort: online ? 40000 : null,
      lanDirectVersion: 3,
    );

ActiveTransfer _transfer(
        String id, String name, String target, bool download, double progress,
        {TransferUiPhase phase = TransferUiPhase.transferring}) =>
    ActiveTransfer(
      routeLabel: 'LAN Direct',
      id: id,
      fileName: name,
      status: phase == TransferUiPhase.waiting
          ? 'Queued'
          : 'Sending over local network…',
      actionLabel: 'Cancel',
      action: () {},
      progress: progress,
      isDownload: download,
      phase: phase,
      targetLabel: target,
      batchIndex: 3,
      batchCount: 12,
      transferredBytes: (1288490188 * progress).round(),
      totalBytes: 1288490188,
      currentSpeedBps: progress > 0 ? 19300000 : null,
      etaRemaining: progress > 0 ? const Duration(seconds: 48) : null,
    );

/// Fills the fakes registered by [setupFakes] with the sample data.
Future<void> loadPreviewData() async {
  await Zap.delete<AuthService>();
  Zap.put<AuthService>(PreviewAuth());
  await Zap.delete<ReceivePreferencesService>();
  Zap.put<ReceivePreferencesService>(
      ReceivePreferencesService(storage: Zap.find<GetStorage>()));
  final box = Zap.find<GetStorage>();
  // A real service in test mode: the settings card reads preferences
  // through an extension a Fake cannot provide.
  Zap.put<NotificationService>(NotificationService(
    storage: box,
    skipPlatformInitializationForTesting: true,
  ));
  Zap.put<QRModuleManager>(FakeQRModuleManager());
  Zap.put<FeedbackSettingsState>(FeedbackSettingsState(storage: box));
  Zap.put<DesktopIntegrationService>(DesktopIntegrationService(storage: box));
  Zap.put<AccountDeletionService>(_FakeAccountDeletion());
  Zap.put<UserDataExportService>(UserDataExportService());
  Zap.put<TransferLogFileService>(FakeTransferLogFileService());
  await Zap.delete<HistoryFeatureState>();
  await Zap.delete<HistoryService>();
  Zap.put<HistoryService>(PreviewHistoryService());
  Zap.put<ProfileFeatureState>(ProfileFeatureState());
  final historyState = PreviewHistoryState();
  Zap.put<HistoryFeatureState>(historyState);
  historyState.history.value = previewHistory();

  final friends = Zap.find<FriendsFeatureState>() as FakeFriendsFeatureState;
  friends.friends.value = [
    _friend('sanya', 'Sanya Joshi', 'sanya', online: true),
    _friend('aditi', 'Aditi Rao', 'aditi', online: true),
    _friend('kabir', 'Kabir Shah', 'kabir', online: true),
    _friend('rohan', 'Rohan Mehta', 'rohan'),
    _friend('neha', 'Neha Iyer', 'neha'),
    _friend('dev', 'Dev Patel', 'dev'),
  ];
  friends.incomingRequests.value = [
    _request('meera', 'Meera Nair'),
    _request('arjun', 'Arjun Das'),
  ];
  friends.outgoingRequests.value = [
    _request('isha', 'Isha Kapoor', incoming: false),
  ];

  (Zap.find<FriendsService>() as FakeFriendsService).friends.value =
      friends.friends.value;
  (Zap.find<DeviceService>() as FakeDeviceService).myDevices.value = [
    _device('mac', "Aditi's MacBook", 'macOS', true),
    _device('pixel', 'Pixel 9', 'Android', true),
    _device('pc', 'Studio PC', 'Windows', false),
  ];

  (Zap.find<LanDirectTransportService>() as FakeLanDirectTransportService)
      .activeTransfers
      .value = [
    _transfer('t1', 'Design review final.mp4', "Aditi's MacBook", false, 0.26),
    _transfer('t2', 'Family photos (38)', 'Sanya Joshi', true, 0.26),
    _transfer('t3', 'Q3-report.pdf', "Aditi's MacBook", false, 0,
        phase: TransferUiPhase.waiting),
  ];
}
