part of 'main_screen_rendering_test.dart';

class FakeQRModuleManager extends Fake
    with ListenableFake
    implements QRModuleManager {}

class FakeTransferSessionService extends Fake
    with ListenableFake
    implements TransferSessionService {}

class FakeTransferSessionReservationService extends Fake
    with ListenableFake
    implements TransferSessionReservationService {}

class FakeTransferTransportOverrideService extends Fake
    with ListenableFake
    implements TransferTransportOverrideService {}

class FakeTransferFeatureFlagsService extends Fake
    with ListenableFake
    implements TransferFeatureFlagsService {}

class FakeReceivePreferencesService extends Fake
    with ListenableFake
    implements ReceivePreferencesService {}

class FakeTransferAutomationService extends Fake
    with ListenableFake
    implements TransferAutomationService {}

class FakeTransferRecoveryService extends Fake
    with ListenableFake
    implements TransferRecoveryService {}

class FakeStorageHealthService extends Fake
    with ListenableFake
    implements StorageHealthService {}

class FakeTransferLogFileService extends Fake
    with ListenableFake
    implements TransferLogFileService {
  @override
  Future<TransferLogFileService> init() async => this;
}

class FakeTransferTelemetryService extends Fake
    with ListenableFake
    implements TransferTelemetryService {}

class FakeTransferOrchestrationService extends Fake
    with ListenableFake
    implements TransferOrchestrationService {}

class FakeDirectTransferService extends Fake
    with ListenableFake
    implements DirectTransferService {}

class FakeLanDirectTransportService extends Fake
    with ListenableFake
    implements LanDirectTransportService {
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class FakeLanDiscoveryService extends Fake
    with ListenableFake
    implements LanDiscoveryService {}

class FakeTransferRequestService extends Fake
    with ListenableFake
    implements TransferRequestService {}

class FakeTransferProgressService extends Fake
    with ListenableFake
    implements TransferProgressService {}

class FakeIncomingTransferWorkflowService extends Fake
    with ListenableFake
    implements IncomingTransferWorkflowService {}

class FakeRemoteSendWorkflowService extends Fake
    with ListenableFake
    implements RemoteSendWorkflowService {}
