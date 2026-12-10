import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../services/asset_preload_service.dart';
import '../../auth/controller/auth_controller.dart';
import '../repository/onboarding_repository.dart';
import 'onboarding_controller.dart';

/// GetX controller coordinating splash initialization, asset precaching,
/// session restoration, and initial route resolution.
class SplashGetxController extends GetxController {
  SplashGetxController({
    OnboardingRepository? repository,
    AssetPreloadService? preloadService,
    this.minDisplayDuration = AppConstants.splashMinDuration,
  }) : _repository = repository ?? LocalOnboardingRepository(),
       _preloadService = preloadService ?? AssetPreloadService();

  final OnboardingRepository _repository;
  final AssetPreloadService _preloadService;
  final Duration minDisplayDuration;

  final RxBool hasStartupError = false.obs;

  Future<String> initializeAndResolveRoute(
    BuildContext context, {
    OnboardingGetxController? onboardingController,
    AuthController? authController,
    Future<void>? skipMinimumDisplay,
  }) async {
    final minDelayCompletion = Completer<void>();
    final minDelayTimer = Timer(minDisplayDuration, () {
      if (!minDelayCompletion.isCompleted) minDelayCompletion.complete();
    });
    skipMinimumDisplay?.then(
      (_) {
        if (!minDelayCompletion.isCompleted) {
          minDelayTimer.cancel();
          minDelayCompletion.complete();
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!minDelayCompletion.isCompleted) {
          minDelayTimer.cancel();
          minDelayCompletion.completeError(error, stackTrace);
        }
      },
    );

    final preloadFuture = _preloadService.preloadAll(context);
    final completedFuture = _repository.hasCompletedOnboarding();
    final authFuture = authController?.loadCurrentUser() ?? Future<void>.value();

    await Future.wait([minDelayCompletion.future, preloadFuture, authFuture]);
    final authError = authController?.error.value;
    if (authError != null) {
      throw StateError('Could not restore the saved user session: $authError');
    }
    final completed = await completedFuture;
    onboardingController?.setCompleted(completed);

    if (!completed) return AppRoutes.onboarding;
    return authController?.currentUser.value == null
        ? AppRoutes.auth
        : AppRoutes.home;
  }
}

/// Route-level GetX binding for the Splash screen.
class SplashBinding extends Bindings {
  @override
  void dependencies() {
    OnboardingBinding().dependencies();
    AuthBinding().dependencies();
    Get.lazyPut<SplashGetxController>(
      () => SplashGetxController(
        repository: Get.find<OnboardingRepository>(),
      ),
    );
  }
}
