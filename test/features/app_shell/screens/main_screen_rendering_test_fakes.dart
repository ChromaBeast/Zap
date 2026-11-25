part of 'main_screen_rendering_test.dart';

class FakeUser extends Fake implements fb.User {
  @override
  String get uid => 'test-user-uid';
  @override
  String get displayName => 'Test User';
  @override
  String get email => 'test@example.com';
  @override
  String? get photoURL => null;
  @override
  bool get emailVerified => true;
  @override
  bool get isAnonymous => false;
}

mixin ListenableFake on Fake implements Listenable {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}

  void onInit() {}
  void onClose() {}
}

class FakeAuthService extends Fake with ListenableFake implements AuthService {
  final _user = NullableAppSignal<fb.User>(FakeUser());
  @override
  fb.User? get currentUser => FakeUser();
  @override
  fb.User? get user => _user.value;
  @override
  bool get isReady => true;
  @override
  bool get hasVerifiedSession => true;
  @override
  bool get needsEmailVerification => false;
  @override
  Stream<fb.User?> get userChanges => Stream.value(FakeUser());
  @override
  void onInit() {}
  @override
  void onClose() {}
  @override
  String? get currentUserId => 'test-user-uid';
}

class FakeFriendsService extends Fake
    with ListenableFake
    implements FriendsService {
  @override
  final friends = <Friend>[].signal;
  @override
  final incomingRequests = <FriendRequest>[].signal;
  void ensureListening() {}
  void refreshPresence() {}
}

class FakeFriendsFeatureState extends Fake
    with ListenableFake
    implements FriendsFeatureState {
  @override
  final friends = <Friend>[].signal;
  @override
  final incomingRequests = <FriendRequest>[].signal;
  @override
  final outgoingRequests = <FriendRequest>[].signal;
  @override
  bool get isLoading => false;
  @override
  final listQuery = ''.signal;
  @override
  final emailController = TextEditingController();
  @override
  final searchResults = <FriendSearchResult>[].signal;
  @override
  final isSearching = false.signal;
  @override
  final searchMessage = 'Find a friend by their handle'.signal;
}

class FakeDeviceService extends Fake
    with ListenableFake
    implements DeviceService {
  @override
  final myDevices = <DeviceModel>[].signal;
  @override
  final shareOnlineStatus = true.signal;
  void goOnline() {}
  void goOffline() {}
  @override
  String? get currentDeviceId => 'test-device-id';
  @override
  String? get currentLocalNetworkPrefix => '192.168.1';
  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => true;
}

class FakeOfflineNearbyService extends Fake
    with ListenableFake
    implements OfflineNearbyService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
  @override
  final isDiscoverable = false.signal;
  @override
  final availability = LocalNearbyAvailability.ready().signal;
  @override
  void startWatchingNearby() {}
}

class FakeNearbyNativeTransportService extends Fake
    with ListenableFake
    implements NearbyNativeTransportService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class FakeSendTargetPreferencesService extends Fake
    with ListenableFake
    implements SendTargetPreferencesService {}

class FakeRemoteShareWorkflow extends Fake
    with ListenableFake
    implements RemoteShareWorkflow {
  @override
  final activeRemoteTransfers = <ActiveTransfer>[];
  @override
  final selectedFiles = <ShareableFile>[].signal;
  @override
  final selectionSortMode = SelectionSortMode.dateAdded.signal;
  @override
  final sendMode = TransferSendMode.auto.signal;
  @override
  final folderScanState = const FolderScanState().signal;
}

class FakeFriendShareWorkflow extends Fake
    with ListenableFake
    implements FriendShareWorkflow {
  @override
  final transfers = <ActiveTransfer>[];
}

class FakeHistoryFeatureState extends Fake
    with ListenableFake
    implements HistoryFeatureState {
  @override
  final history = <TransferHistoryTableData>[].signal;
  @override
  final recentTerminalHistory = <TransferHistoryTableData>[].signal;
  @override
  final searchQuery = ''.signal;
  @override
  final filterState = const HistoryFilterState().signal;
  @override
  final bulkState = const HistoryBulkSelectionState().signal;

  @override
  List<TransferHistoryTableData> get filteredHistory => [];


  @override
  HistoryAnalyticsSnapshot get analytics => const HistoryAnalyticsSnapshot(
        total: 0,
        sentCount: 0,
        receivedCount: 0,
        totalBytes: 0,
        successCount: 0,
        failureCount: 0,
        trendDeltaCount: 0,
        trendPercent: 0.0,
      );
}

class FakeHistoryService extends Fake
    with ListenableFake
    implements HistoryService {
  @override
  Stream<List<TransferHistoryTableData>> watchHistory({int? limit}) =>
      Stream.value([]);
  @override
  Stream<List<TransferHistoryTableData>> watchTerminalHistory({int? limit}) =>
      Stream.value([]);
  @override
  Future<List<TransferHistoryTableData>> getHistory({int? limit}) async => [];
}

class FakeTransferHistoryMetadataService extends Fake
    with ListenableFake
    implements TransferHistoryMetadataService {
  @override
  TransferHistoryMetadata? metadataForHistory(String id) => null;
}

class FakeMainShellState extends Fake
    with ListenableFake
    implements MainShellState {
  @override
  final selectedIndex = 0;
  @override
  final navBadges = const NavBadgeState().signal;
  @override
  void changeIndex(int index) {}
}

class FakeWebRTCManager extends Fake
    with ListenableFake
    implements WebRTCManager {
  @override
  void dispose() {}
}

class FakeNotificationService extends Fake
    with ListenableFake
    implements NotificationService {
  Future<void> init() async {}
  @override
  void cleanup() {}
}

class FakeShareService extends Fake
    with ListenableFake
    implements ShareService {}

class FakeSmartTransferCoordinator extends Fake
    with ListenableFake
    implements SmartTransferCoordinator {}

class FakeTransferWorkflowWarmupService extends Fake
    with ListenableFake
    implements TransferWorkflowWarmupService {
  @override
  bool get hasWarmControllers => true;
  @override
  Future<void> warmConnectivity() async {}
  @override
  Future<void> warmControllers() async {}
}
