import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/models/realtime_presence_models.dart';

class DeviceRegistrationRecord {
  final Map<String, dynamic> publicData;
  final Map<String, dynamic> privateData;
  final PresenceDeviceEntry presence;

  const DeviceRegistrationRecord({
    required this.publicData,
    required this.privateData,
    required this.presence,
  });
}

/// Abstract repository for device data operations.
/// This separation enables:
/// - Easy testing with mock implementations
/// - Potential data source switching (Firebase, local, etc.)
/// - Cleaner service layer focused on business logic
abstract class DeviceRepository {
  /// Stream of user's devices (excludes current device).
  Stream<List<DeviceModel>> getDevicesStream(
      String userId, String? excludeDeviceId);

  /// Registers or updates a device.
  Future<void> upsertDevice(
      String userId, String deviceId, DeviceRegistrationRecord record);

  /// Sets up disconnect handler for online status.
  Future<void> setupDisconnectHandler(String userId, String deviceId);

  /// Updates sharing status for a device.
  Future<void> updateSharingStatus(
      String userId, String deviceId, int? port, String? fileName);

  /// Updates FCM token for a device.
  Future<void> updateFcmToken(String userId, String deviceId, String token);
}
