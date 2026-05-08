import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';

class OnboardingService extends AppResource {
  static const _globalKey = 'onboarding.completed';
  static const _legacyPrefix = 'onboarding.completed.';

  OnboardingService({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  bool shouldShow() {
    if (_storage.read<bool>(_globalKey) == true) {
      return false;
    }
    for (final rawKey in _storage.getKeys()) {
      final key = rawKey?.toString();
      if (key == null || !key.startsWith(_legacyPrefix)) {
        continue;
      }
      if (_storage.read<bool>(key) == true) {
        return false;
      }
    }
    return true;
  }

  Future<void> markCompleted() async {
    await _storage.write(_globalKey, true);
  }
}
