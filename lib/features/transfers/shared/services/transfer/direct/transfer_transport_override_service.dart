import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';

enum TransferTransportOverride {
  auto,
  forceDirect,
  forceRelay,
}

extension TransferTransportOverrideX on TransferTransportOverride {
  String get storageValue {
    switch (this) {
      case TransferTransportOverride.auto:
        return 'auto';
      case TransferTransportOverride.forceDirect:
        return 'forceDirect';
      case TransferTransportOverride.forceRelay:
        return 'forceRelay';
    }
  }

  String get label {
    switch (this) {
      case TransferTransportOverride.auto:
        return AppCopy.text('ui126befb6');
      case TransferTransportOverride.forceDirect:
        return AppCopy.text('ui8570d5');
      case TransferTransportOverride.forceRelay:
        return AppCopy.text('uid8ab261d');
    }
  }

  static TransferTransportOverride fromStorageValue(String? raw) {
    return TransferTransportOverride.values.firstWhere(
      (value) => value.storageValue == raw,
      orElse: () => TransferTransportOverride.auto,
    );
  }
}

class TransferTransportOverrideService extends AppResource {
  static const _storageKey = 'transfer_transport_override';

  final GetStorage _storage;

  TransferTransportOverrideService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  final _override = TransferTransportOverride.auto.signal;

  TransferTransportOverride get overrideMode => _override.value;
  AppSignal<TransferTransportOverride> get overrideChanges => _override;

  @override
  void onInit() {
    super.onInit();
    _override.value = TransferTransportOverrideX.fromStorageValue(
      _storage.read<String>(_storageKey),
    );
  }

  void setOverride(TransferTransportOverride value) {
    _override.value = value;
    _storage.write(_storageKey, value.storageValue);
  }

  bool get isForced => overrideMode != TransferTransportOverride.auto;
}
