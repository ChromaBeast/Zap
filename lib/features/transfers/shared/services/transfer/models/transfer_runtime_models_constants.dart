part of 'transfer_runtime_models.dart';

class TransferProgressStatus {
  static const String transferring = 'transferring';
  static const String done = 'done';
  static const String cancelled = 'cancelled';
  static const String pending = 'pending';
  static const String failed = 'failed';
}

class TransferAuthorizationMode {
  static const String unknown = 'unknown';
  static const String self = 'self';
  static const String friends = 'friends';
  static const String nearby = 'nearby';
}

class TransferRuntimeStage {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String connecting = 'connecting';
  static const String transferring = 'transferring';
  static const String finalizing = 'finalizing';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  static const String failed = 'failed';
}

class TransferIdentityVerificationState {
  static const String unknown = 'unknown';
  static const String notApplicable = 'not_applicable';
  static const String pending = 'pending';
  static const String verified = 'verified';
  static const String unverified = 'unverified';
  static const String mismatch = 'mismatch';
}

class TransferEncryptionMode {
  static const String unknown = 'unknown';
  static const String transportOnly = 'transport_only';
  static const String appLayer = 'app_layer';
}

class TransferTuningProfile {
  static const String unknown = 'unknown';
  static const String lanSocket = 'lan_socket';
  static const String nearbyNative = 'nearby_native';
  static const String nearbyCompat = 'nearby_compat';
  static const String webrtcDirect = 'webrtc_direct';
  static const String webrtcRelay = 'webrtc_relay';
}

class TransferRuntimeEndpointState {
  static const String pending = 'pending';
  static const String accepted = 'accepted';
  static const String connecting = 'connecting';
  static const String transferring = 'transferring';
  static const String finalizing = 'finalizing';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';
  static const String failed = 'failed';
}

class TransferRouteKind {
  static const String unknown = 'unknown';
  static const String lan = 'lan';
  static const String nearby = 'nearby';
  static const String remote = 'remote';
}

class TransferConnectionSubtype {
  static const String unknown = 'unknown';
  static const String lanSocket = 'lan_socket';
  static const String nearbyNative = 'nearby_native';
  static const String nearbyCompat = 'nearby_compat';
  static const String webrtcDirect = 'webrtc_direct';
  static const String webrtcRelay = 'webrtc_relay';
}

