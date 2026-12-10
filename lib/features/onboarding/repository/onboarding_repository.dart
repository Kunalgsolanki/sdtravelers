import '../../../core/services/storage_service.dart';
import '../../../core/utils/app_constants.dart';

abstract interface class OnboardingRepository {
  Future<bool> hasCompletedOnboarding();
  Future<void> setOnboardingCompleted(bool completed);
}

class LocalOnboardingRepository implements OnboardingRepository {
  LocalOnboardingRepository({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  final LocalStorageService _storage;

  @override
  Future<bool> hasCompletedOnboarding() async {
    return await _storage.getBool(AppConstants.onboardingCompletedKey) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    final saved = await _storage.saveBool(
      AppConstants.onboardingCompletedKey,
      completed,
    );
    if (!saved) throw StateError('Could not save onboarding status.');
  }
}
