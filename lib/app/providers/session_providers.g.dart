// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(webRtcManager)
final webRtcManagerProvider = WebRtcManagerProvider._();

final class WebRtcManagerProvider
    extends $FunctionalProvider<WebRTCManager, WebRTCManager, WebRTCManager>
    with $Provider<WebRTCManager> {
  WebRtcManagerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'webRtcManagerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$webRtcManagerHash();

  @$internal
  @override
  $ProviderElement<WebRTCManager> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WebRTCManager create(Ref ref) {
    return webRtcManager(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WebRTCManager value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WebRTCManager>(value),
    );
  }
}

String _$webRtcManagerHash() => r'646dfd069a62385cb93c70932e01f214c8a18bd8';

@ProviderFor(deviceService)
final deviceServiceProvider = DeviceServiceProvider._();

final class DeviceServiceProvider
    extends $FunctionalProvider<DeviceService, DeviceService, DeviceService>
    with $Provider<DeviceService> {
  DeviceServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'deviceServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deviceServiceHash();

  @$internal
  @override
  $ProviderElement<DeviceService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DeviceService create(Ref ref) {
    return deviceService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceService>(value),
    );
  }
}

String _$deviceServiceHash() => r'916354061cb88e12f45b01c349d620e64503ad68';

@ProviderFor(transferSessionService)
final transferSessionServiceProvider = TransferSessionServiceProvider._();

final class TransferSessionServiceProvider extends $FunctionalProvider<
    TransferSessionService,
    TransferSessionService,
    TransferSessionService> with $Provider<TransferSessionService> {
  TransferSessionServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferSessionServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferSessionServiceHash();

  @$internal
  @override
  $ProviderElement<TransferSessionService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferSessionService create(Ref ref) {
    return transferSessionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferSessionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferSessionService>(value),
    );
  }
}

String _$transferSessionServiceHash() =>
    r'40d9f1036452f8b96454cb4812ee207cbaebf889';

@ProviderFor(transferSessionReservationService)
final transferSessionReservationServiceProvider =
    TransferSessionReservationServiceProvider._();

final class TransferSessionReservationServiceProvider
    extends $FunctionalProvider<TransferSessionReservationService,
        TransferSessionReservationService, TransferSessionReservationService>
    with $Provider<TransferSessionReservationService> {
  TransferSessionReservationServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferSessionReservationServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() =>
      _$transferSessionReservationServiceHash();

  @$internal
  @override
  $ProviderElement<TransferSessionReservationService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferSessionReservationService create(Ref ref) {
    return transferSessionReservationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferSessionReservationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<TransferSessionReservationService>(value),
    );
  }
}

String _$transferSessionReservationServiceHash() =>
    r'2a51b0baa292a2297501da2dbc64f14dd03b2870';

@ProviderFor(transferTransportOverrideService)
final transferTransportOverrideServiceProvider =
    TransferTransportOverrideServiceProvider._();

final class TransferTransportOverrideServiceProvider
    extends $FunctionalProvider<TransferTransportOverrideService,
        TransferTransportOverrideService, TransferTransportOverrideService>
    with $Provider<TransferTransportOverrideService> {
  TransferTransportOverrideServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferTransportOverrideServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferTransportOverrideServiceHash();

  @$internal
  @override
  $ProviderElement<TransferTransportOverrideService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferTransportOverrideService create(Ref ref) {
    return transferTransportOverrideService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferTransportOverrideService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<TransferTransportOverrideService>(value),
    );
  }
}

String _$transferTransportOverrideServiceHash() =>
    r'ef36b3aaa51262b5067171515395e55987305ba0';

@ProviderFor(transferFeatureFlagsService)
final transferFeatureFlagsServiceProvider =
    TransferFeatureFlagsServiceProvider._();

final class TransferFeatureFlagsServiceProvider extends $FunctionalProvider<
    TransferFeatureFlagsService,
    TransferFeatureFlagsService,
    TransferFeatureFlagsService> with $Provider<TransferFeatureFlagsService> {
  TransferFeatureFlagsServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferFeatureFlagsServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferFeatureFlagsServiceHash();

  @$internal
  @override
  $ProviderElement<TransferFeatureFlagsService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferFeatureFlagsService create(Ref ref) {
    return transferFeatureFlagsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferFeatureFlagsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferFeatureFlagsService>(value),
    );
  }
}

String _$transferFeatureFlagsServiceHash() =>
    r'01d158c020e5d0f34cf1fb54255d2df5fdd2dd0b';

@ProviderFor(transferFeedbackService)
final transferFeedbackServiceProvider = TransferFeedbackServiceProvider._();

final class TransferFeedbackServiceProvider extends $FunctionalProvider<
    TransferFeedbackService,
    TransferFeedbackService,
    TransferFeedbackService> with $Provider<TransferFeedbackService> {
  TransferFeedbackServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferFeedbackServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferFeedbackServiceHash();

  @$internal
  @override
  $ProviderElement<TransferFeedbackService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferFeedbackService create(Ref ref) {
    return transferFeedbackService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferFeedbackService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferFeedbackService>(value),
    );
  }
}

String _$transferFeedbackServiceHash() =>
    r'c2e424660fa8be74dc648ef6ce442ae5f10c1364';

@ProviderFor(receivePreferencesService)
final receivePreferencesServiceProvider = ReceivePreferencesServiceProvider._();

final class ReceivePreferencesServiceProvider extends $FunctionalProvider<
    ReceivePreferencesService,
    ReceivePreferencesService,
    ReceivePreferencesService> with $Provider<ReceivePreferencesService> {
  ReceivePreferencesServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'receivePreferencesServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$receivePreferencesServiceHash();

  @$internal
  @override
  $ProviderElement<ReceivePreferencesService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReceivePreferencesService create(Ref ref) {
    return receivePreferencesService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReceivePreferencesService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReceivePreferencesService>(value),
    );
  }
}

String _$receivePreferencesServiceHash() =>
    r'ba24d10be8b5fba98f478833cdce5a3e88a51d45';

@ProviderFor(sendTargetPreferencesService)
final sendTargetPreferencesServiceProvider =
    SendTargetPreferencesServiceProvider._();

final class SendTargetPreferencesServiceProvider extends $FunctionalProvider<
    SendTargetPreferencesService,
    SendTargetPreferencesService,
    SendTargetPreferencesService> with $Provider<SendTargetPreferencesService> {
  SendTargetPreferencesServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sendTargetPreferencesServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sendTargetPreferencesServiceHash();

  @$internal
  @override
  $ProviderElement<SendTargetPreferencesService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SendTargetPreferencesService create(Ref ref) {
    return sendTargetPreferencesService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendTargetPreferencesService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendTargetPreferencesService>(value),
    );
  }
}

String _$sendTargetPreferencesServiceHash() =>
    r'984ba7f4f2db512343e149634160ea3d66060622';

@ProviderFor(sendSchedulePresetService)
final sendSchedulePresetServiceProvider = SendSchedulePresetServiceProvider._();

final class SendSchedulePresetServiceProvider extends $FunctionalProvider<
    SendSchedulePresetService,
    SendSchedulePresetService,
    SendSchedulePresetService> with $Provider<SendSchedulePresetService> {
  SendSchedulePresetServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sendSchedulePresetServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sendSchedulePresetServiceHash();

  @$internal
  @override
  $ProviderElement<SendSchedulePresetService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SendSchedulePresetService create(Ref ref) {
    return sendSchedulePresetService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SendSchedulePresetService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SendSchedulePresetService>(value),
    );
  }
}

String _$sendSchedulePresetServiceHash() =>
    r'4e96b53e6cc59e0535f0b717daba18598b90fd74';

@ProviderFor(transferAutomationService)
final transferAutomationServiceProvider = TransferAutomationServiceProvider._();

final class TransferAutomationServiceProvider extends $FunctionalProvider<
    TransferAutomationService,
    TransferAutomationService,
    TransferAutomationService> with $Provider<TransferAutomationService> {
  TransferAutomationServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferAutomationServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferAutomationServiceHash();

  @$internal
  @override
  $ProviderElement<TransferAutomationService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferAutomationService create(Ref ref) {
    return transferAutomationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferAutomationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferAutomationService>(value),
    );
  }
}

String _$transferAutomationServiceHash() =>
    r'149eb0d648a563e74cb0cb055e26b75825e2fa63';

@ProviderFor(transferHistoryMetadataService)
final transferHistoryMetadataServiceProvider =
    TransferHistoryMetadataServiceProvider._();

final class TransferHistoryMetadataServiceProvider extends $FunctionalProvider<
        TransferHistoryMetadataService,
        TransferHistoryMetadataService,
        TransferHistoryMetadataService>
    with $Provider<TransferHistoryMetadataService> {
  TransferHistoryMetadataServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferHistoryMetadataServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferHistoryMetadataServiceHash();

  @$internal
  @override
  $ProviderElement<TransferHistoryMetadataService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferHistoryMetadataService create(Ref ref) {
    return transferHistoryMetadataService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferHistoryMetadataService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<TransferHistoryMetadataService>(value),
    );
  }
}

String _$transferHistoryMetadataServiceHash() =>
    r'9277cb37429b5bb4ccf3493467c44ef10899b69b';

@ProviderFor(transferRecoveryService)
final transferRecoveryServiceProvider = TransferRecoveryServiceProvider._();

final class TransferRecoveryServiceProvider extends $FunctionalProvider<
    TransferRecoveryService,
    TransferRecoveryService,
    TransferRecoveryService> with $Provider<TransferRecoveryService> {
  TransferRecoveryServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferRecoveryServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferRecoveryServiceHash();

  @$internal
  @override
  $ProviderElement<TransferRecoveryService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferRecoveryService create(Ref ref) {
    return transferRecoveryService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferRecoveryService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferRecoveryService>(value),
    );
  }
}

String _$transferRecoveryServiceHash() =>
    r'903a45d9e1c00757a63c85c4405d88d054b8d2c6';

@ProviderFor(storageHealthService)
final storageHealthServiceProvider = StorageHealthServiceProvider._();

final class StorageHealthServiceProvider extends $FunctionalProvider<
    StorageHealthService,
    StorageHealthService,
    StorageHealthService> with $Provider<StorageHealthService> {
  StorageHealthServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'storageHealthServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$storageHealthServiceHash();

  @$internal
  @override
  $ProviderElement<StorageHealthService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StorageHealthService create(Ref ref) {
    return storageHealthService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StorageHealthService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StorageHealthService>(value),
    );
  }
}

String _$storageHealthServiceHash() =>
    r'd746eced842b051485297db596c87e9ed2196aec';

@ProviderFor(transferLogFileService)
final transferLogFileServiceProvider = TransferLogFileServiceProvider._();

final class TransferLogFileServiceProvider extends $FunctionalProvider<
    TransferLogFileService,
    TransferLogFileService,
    TransferLogFileService> with $Provider<TransferLogFileService> {
  TransferLogFileServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferLogFileServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferLogFileServiceHash();

  @$internal
  @override
  $ProviderElement<TransferLogFileService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferLogFileService create(Ref ref) {
    return transferLogFileService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferLogFileService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferLogFileService>(value),
    );
  }
}

String _$transferLogFileServiceHash() =>
    r'06b2fbdfdec888b23f655ec24d1544cbfbd1c0c1';

@ProviderFor(transferTelemetryService)
final transferTelemetryServiceProvider = TransferTelemetryServiceProvider._();

final class TransferTelemetryServiceProvider extends $FunctionalProvider<
    TransferTelemetryService,
    TransferTelemetryService,
    TransferTelemetryService> with $Provider<TransferTelemetryService> {
  TransferTelemetryServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferTelemetryServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferTelemetryServiceHash();

  @$internal
  @override
  $ProviderElement<TransferTelemetryService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferTelemetryService create(Ref ref) {
    return transferTelemetryService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferTelemetryService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferTelemetryService>(value),
    );
  }
}

String _$transferTelemetryServiceHash() =>
    r'a385533fb6ad20321dc9a8dac2267eef13a10963';

@ProviderFor(transferOrchestrationService)
final transferOrchestrationServiceProvider =
    TransferOrchestrationServiceProvider._();

final class TransferOrchestrationServiceProvider extends $FunctionalProvider<
    TransferOrchestrationService,
    TransferOrchestrationService,
    TransferOrchestrationService> with $Provider<TransferOrchestrationService> {
  TransferOrchestrationServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferOrchestrationServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferOrchestrationServiceHash();

  @$internal
  @override
  $ProviderElement<TransferOrchestrationService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferOrchestrationService create(Ref ref) {
    return transferOrchestrationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferOrchestrationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferOrchestrationService>(value),
    );
  }
}

String _$transferOrchestrationServiceHash() =>
    r'66fd78867c5e05c9873f47e7bf7787df593c1f4e';

@ProviderFor(directTransferService)
final directTransferServiceProvider = DirectTransferServiceProvider._();

final class DirectTransferServiceProvider extends $FunctionalProvider<
    DirectTransferService,
    DirectTransferService,
    DirectTransferService> with $Provider<DirectTransferService> {
  DirectTransferServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'directTransferServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$directTransferServiceHash();

  @$internal
  @override
  $ProviderElement<DirectTransferService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DirectTransferService create(Ref ref) {
    return directTransferService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DirectTransferService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DirectTransferService>(value),
    );
  }
}

String _$directTransferServiceHash() =>
    r'70e7b3b29f8eb9f7115e94a83eb15bf69558c3d6';

@ProviderFor(lanDirectTransportService)
final lanDirectTransportServiceProvider = LanDirectTransportServiceProvider._();

final class LanDirectTransportServiceProvider extends $FunctionalProvider<
    LanDirectTransportService,
    LanDirectTransportService,
    LanDirectTransportService> with $Provider<LanDirectTransportService> {
  LanDirectTransportServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'lanDirectTransportServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lanDirectTransportServiceHash();

  @$internal
  @override
  $ProviderElement<LanDirectTransportService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LanDirectTransportService create(Ref ref) {
    return lanDirectTransportService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LanDirectTransportService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LanDirectTransportService>(value),
    );
  }
}

String _$lanDirectTransportServiceHash() =>
    r'cb41fa8f2d30123bd86e154742098baaf8df1ea0';

@ProviderFor(lanDiscoveryService)
final lanDiscoveryServiceProvider = LanDiscoveryServiceProvider._();

final class LanDiscoveryServiceProvider extends $FunctionalProvider<
    LanDiscoveryService,
    LanDiscoveryService,
    LanDiscoveryService> with $Provider<LanDiscoveryService> {
  LanDiscoveryServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'lanDiscoveryServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$lanDiscoveryServiceHash();

  @$internal
  @override
  $ProviderElement<LanDiscoveryService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LanDiscoveryService create(Ref ref) {
    return lanDiscoveryService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LanDiscoveryService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LanDiscoveryService>(value),
    );
  }
}

String _$lanDiscoveryServiceHash() =>
    r'a753958ec0e969be99c653f61432aa03420aaad7';

@ProviderFor(nearbyNativeTransportService)
final nearbyNativeTransportServiceProvider =
    NearbyNativeTransportServiceProvider._();

final class NearbyNativeTransportServiceProvider extends $FunctionalProvider<
    NearbyNativeTransportService,
    NearbyNativeTransportService,
    NearbyNativeTransportService> with $Provider<NearbyNativeTransportService> {
  NearbyNativeTransportServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'nearbyNativeTransportServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$nearbyNativeTransportServiceHash();

  @$internal
  @override
  $ProviderElement<NearbyNativeTransportService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NearbyNativeTransportService create(Ref ref) {
    return nearbyNativeTransportService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NearbyNativeTransportService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NearbyNativeTransportService>(value),
    );
  }
}

String _$nearbyNativeTransportServiceHash() =>
    r'c796ec379fc6e93fa7625f5864510c81b497c470';

@ProviderFor(smartTransferRoutePlanner)
final smartTransferRoutePlannerProvider = SmartTransferRoutePlannerProvider._();

final class SmartTransferRoutePlannerProvider extends $FunctionalProvider<
    SmartTransferRoutePlanner,
    SmartTransferRoutePlanner,
    SmartTransferRoutePlanner> with $Provider<SmartTransferRoutePlanner> {
  SmartTransferRoutePlannerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'smartTransferRoutePlannerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$smartTransferRoutePlannerHash();

  @$internal
  @override
  $ProviderElement<SmartTransferRoutePlanner> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SmartTransferRoutePlanner create(Ref ref) {
    return smartTransferRoutePlanner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SmartTransferRoutePlanner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SmartTransferRoutePlanner>(value),
    );
  }
}

String _$smartTransferRoutePlannerHash() =>
    r'341588f014d1f7e6caee7907c6c2e6f383834cfb';

@ProviderFor(transferRequestService)
final transferRequestServiceProvider = TransferRequestServiceProvider._();

final class TransferRequestServiceProvider extends $FunctionalProvider<
    TransferRequestService,
    TransferRequestService,
    TransferRequestService> with $Provider<TransferRequestService> {
  TransferRequestServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferRequestServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferRequestServiceHash();

  @$internal
  @override
  $ProviderElement<TransferRequestService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferRequestService create(Ref ref) {
    return transferRequestService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferRequestService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferRequestService>(value),
    );
  }
}

String _$transferRequestServiceHash() =>
    r'08b6e3f7376709f518de25c563b603dfc87ff792';

@ProviderFor(transferProgressService)
final transferProgressServiceProvider = TransferProgressServiceProvider._();

final class TransferProgressServiceProvider extends $FunctionalProvider<
    TransferProgressService,
    TransferProgressService,
    TransferProgressService> with $Provider<TransferProgressService> {
  TransferProgressServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'transferProgressServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$transferProgressServiceHash();

  @$internal
  @override
  $ProviderElement<TransferProgressService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TransferProgressService create(Ref ref) {
    return transferProgressService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferProgressService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferProgressService>(value),
    );
  }
}

String _$transferProgressServiceHash() =>
    r'e0c5e90b34f153757d91d8c48771e3052971e2ae';

@ProviderFor(incomingTransferWorkflowService)
final incomingTransferWorkflowServiceProvider =
    IncomingTransferWorkflowServiceProvider._();

final class IncomingTransferWorkflowServiceProvider extends $FunctionalProvider<
        IncomingTransferWorkflowService,
        IncomingTransferWorkflowService,
        IncomingTransferWorkflowService>
    with $Provider<IncomingTransferWorkflowService> {
  IncomingTransferWorkflowServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'incomingTransferWorkflowServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$incomingTransferWorkflowServiceHash();

  @$internal
  @override
  $ProviderElement<IncomingTransferWorkflowService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IncomingTransferWorkflowService create(Ref ref) {
    return incomingTransferWorkflowService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IncomingTransferWorkflowService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<IncomingTransferWorkflowService>(value),
    );
  }
}

String _$incomingTransferWorkflowServiceHash() =>
    r'617966f32299c6fd8d2a4937d4321d98988388cf';

@ProviderFor(remoteSendWorkflowService)
final remoteSendWorkflowServiceProvider = RemoteSendWorkflowServiceProvider._();

final class RemoteSendWorkflowServiceProvider extends $FunctionalProvider<
    RemoteSendWorkflowService,
    RemoteSendWorkflowService,
    RemoteSendWorkflowService> with $Provider<RemoteSendWorkflowService> {
  RemoteSendWorkflowServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'remoteSendWorkflowServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$remoteSendWorkflowServiceHash();

  @$internal
  @override
  $ProviderElement<RemoteSendWorkflowService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RemoteSendWorkflowService create(Ref ref) {
    return remoteSendWorkflowService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteSendWorkflowService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteSendWorkflowService>(value),
    );
  }
}

String _$remoteSendWorkflowServiceHash() =>
    r'9ecb0bfae0c0e71d49414cdff62cf3a3993f9289';

@ProviderFor(qrModuleManager)
final qrModuleManagerProvider = QrModuleManagerProvider._();

final class QrModuleManagerProvider extends $FunctionalProvider<QRModuleManager,
    QRModuleManager, QRModuleManager> with $Provider<QRModuleManager> {
  QrModuleManagerProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'qrModuleManagerProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$qrModuleManagerHash();

  @$internal
  @override
  $ProviderElement<QRModuleManager> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QRModuleManager create(Ref ref) {
    return qrModuleManager(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QRModuleManager value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QRModuleManager>(value),
    );
  }
}

String _$qrModuleManagerHash() => r'44e81e8b42f6f28418a6072941c7aebf4038330c';

@ProviderFor(notificationService)
final notificationServiceProvider = NotificationServiceProvider._();

final class NotificationServiceProvider extends $FunctionalProvider<
    NotificationService,
    NotificationService,
    NotificationService> with $Provider<NotificationService> {
  NotificationServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'notificationServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$notificationServiceHash();

  @$internal
  @override
  $ProviderElement<NotificationService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NotificationService create(Ref ref) {
    return notificationService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationService>(value),
    );
  }
}

String _$notificationServiceHash() =>
    r'6b212a09c1f8d9e14053edb01d322ed39fd666e2';

@ProviderFor(shareService)
final shareServiceProvider = ShareServiceProvider._();

final class ShareServiceProvider
    extends $FunctionalProvider<ShareService, ShareService, ShareService>
    with $Provider<ShareService> {
  ShareServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'shareServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$shareServiceHash();

  @$internal
  @override
  $ProviderElement<ShareService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShareService create(Ref ref) {
    return shareService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShareService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShareService>(value),
    );
  }
}

String _$shareServiceHash() => r'febf4083fa73600e40087728fa64b0c0f270dfa1';

@ProviderFor(localNearbyService)
final localNearbyServiceProvider = LocalNearbyServiceProvider._();

final class LocalNearbyServiceProvider extends $FunctionalProvider<
    LocalNearbyService,
    LocalNearbyService,
    LocalNearbyService> with $Provider<LocalNearbyService> {
  LocalNearbyServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'localNearbyServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$localNearbyServiceHash();

  @$internal
  @override
  $ProviderElement<LocalNearbyService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocalNearbyService create(Ref ref) {
    return localNearbyService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocalNearbyService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocalNearbyService>(value),
    );
  }
}

String _$localNearbyServiceHash() =>
    r'3f0e2ac94b5454a2638f8bf46977f53c684ba08e';

@ProviderFor(authenticatedSessionServices)
final authenticatedSessionServicesProvider =
    AuthenticatedSessionServicesProvider._();

final class AuthenticatedSessionServicesProvider
    extends $FunctionalProvider<void, void, void> with $Provider<void> {
  AuthenticatedSessionServicesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'authenticatedSessionServicesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authenticatedSessionServicesHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return authenticatedSessionServices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$authenticatedSessionServicesHash() =>
    r'7f838de180d56458041dd046b3bf2a38c4dfca6f';
