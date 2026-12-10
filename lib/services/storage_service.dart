import 'local_storage_service.dart';
import '../utils/constants.dart';

/// Persists lightweight user preferences outside widgets and providers.
class StorageService {
  StorageService({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  final LocalStorageService _storage;

  Future<bool> hasCompletedOnboarding() async {
    return await _storage.getBool(AppConstants.onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    final saved = await _storage.saveBool(
      AppConstants.onboardingCompletedKey,
      completed,
    );
    if (!saved) throw StateError('Could not save onboarding status.');
  }
}
