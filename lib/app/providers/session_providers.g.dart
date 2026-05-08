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

String _$webRtcManagerHash() => r'b52e7fbcb50b46deec6fc4c2728a9abea7dfa344';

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

String _$deviceServiceHash() => r'a722eb7ec5a7437d0bcaf8d3a49d22d17207db2a';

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
    r'0b51fb08fecf125729fcff9b85982c03e556bf36';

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
    r'107b336b9796dbfa4fe69653c114462ea7902400';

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
    r'2c5fc9b75b576d90b481730422a8cfbf6e973398';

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
    r'f20d643b348bf4c43c81c84d877ff40a592d43de';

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
    r'9bcc0d6cd523076cd49cb4e11cd5d15efbcd63c5';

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
    r'bcf15f4e68e13bd8f9e9251c4c0c03c8d9553f66';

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
    r'031bb82f40d011f88e46e0abaf760ff31e41e88a';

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
    r'f7acccee2514da162156fb0f4c50abe8d1d74d45';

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
    r'f192028d16ee291763535b1a4389c18551a05405';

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
    r'522a667b294677ca5112dba8945ab25f4b6885ba';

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
    r'fd96d86880591350d43f9e19d51942bb3ebe95c5';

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
    r'a5b5b7a87dc304a2017d4dcb862a0c23577c9fbe';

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
    r'21b3b7e5d627e79dc61c92baaa41e81f98acb36c';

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
    r'516f4777981a6ca8dd2efa45e9313e4319570658';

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
    r'485e923061cad600419a6b89a6f757897f5d9868';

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
    r'b5382f3033ab77cbd27ebee545895af8ec840079';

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
    r'6f2749ec74478e237f065ee8f9f9dd2396539a45';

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
    r'7fa7d5db60033f0fb0b6af5fcc4f2baa0e8fc3e3';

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
    r'29a77e57c4b823f5ded472595f28e02e6415ff4e';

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
    r'7486e551eb9f6011e9854919851de32b709c3586';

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
    r'2ef123b7fa6e61cfd9c5b97285be18ed14c04702';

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
    r'25851df64934c74176d8050cb7173028b7514191';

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
    r'95545fee0824c0fb6c0cdfd7f7a33e0060631c54';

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

String _$qrModuleManagerHash() => r'f730522b87d9f76982f08efdbdf0ef306619548c';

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
    r'9c469e03e3f005d955bba233ad7e83dddf9fda1c';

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

String _$shareServiceHash() => r'ac31eb69c2fa75447e07051a358a9677a5d0fa4c';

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
    r'eb6fa1011ade9a8f268930cd133a82f59c06ec1a';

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
    r'63c19cf49513ad2889498d78c7697389389ca68a';
