import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';

class OnboardingService extends AppResource {
  static const _globalKey = 'onboarding.completed';
  static const _legacyPrefix = 'onboarding.completed.';

  OnboardingService({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;
  final isCompleted = false.signal;

  @override
  void onInit() {
    super.onInit();
    isCompleted.value = _readCompletedState();
  }

  bool shouldShow() {
    return !isCompleted.value;
  }

  Future<void> markCompleted() async {
    isCompleted.value = true;
    await _storage.write(_globalKey, true);
  }

  bool _readCompletedState() {
    if (_storage.read<bool>(_globalKey) == true) {
      return true;
    }
    for (final rawKey in _storage.getKeys()) {
      final key = rawKey?.toString();
      if (key == null || !key.startsWith(_legacyPrefix)) {
        continue;
      }
      if (_storage.read<bool>(key) == true) {
        return true;
      }
    }
    return false;
  }
}
