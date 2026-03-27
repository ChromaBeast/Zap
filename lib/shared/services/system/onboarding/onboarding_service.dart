import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class OnboardingService extends GetxService {
  OnboardingService({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  String _keyForUser(String? uid) =>
      uid == null ? 'onboarding.completed' : 'onboarding.completed.$uid';

  bool shouldShowForUser(String? uid) =>
      !(_storage.read<bool>(_keyForUser(uid)) ?? false);

  Future<void> markCompletedForUser(String? uid) async {
    await _storage.write(_keyForUser(uid), true);
  }
}
