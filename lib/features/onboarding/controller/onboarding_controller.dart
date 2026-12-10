import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/app_helpers.dart';
import '../models/onboarding_step_model.dart';
import '../repository/onboarding_repository.dart';

/// GetX controller managing onboarding steps, pagination, and persistence.
class OnboardingGetxController extends GetxController {
  OnboardingGetxController({
    OnboardingRepository? repository,
    List<OnboardingStepModel>? steps,
  }) : _repository = repository ?? LocalOnboardingRepository(),
       steps = steps ?? OnboardingStepModel.defaultSteps;

  final OnboardingRepository _repository;
  final List<OnboardingStepModel> steps;
  late final PageController pageController;

  final RxInt currentIndex = 0.obs;
  final RxBool hasCompletedOnboarding = false.obs;
  final RxBool isSubmitting = false.obs;

  int get stepCount => steps.length;
  bool get isLastStep => currentIndex.value >= steps.length - 1;
  OnboardingStepModel get currentStep => steps[currentIndex.value];

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: currentIndex.value);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void setCurrentIndex(int index) {
    if (index < 0 || index >= steps.length || index == currentIndex.value) {
      return;
    }
    currentIndex.value = index;
  }

  void setCompleted(bool completed) {
    hasCompletedOnboarding.value = completed;
  }

  void resetProgress() {
    currentIndex.value = 0;
    isSubmitting.value = false;
  }

  void onPageChanged(int index) {
    if (index == currentIndex.value) return;
    currentIndex.value = index;
    AppHelpers.hapticSelection();
  }

  Future<void> jumpToPage(int index) async {
    await AppHelpers.hapticSelection();
    if (!pageController.hasClients) return;
    await pageController.animateToPage(
      index,
      duration: AppConstants.pageTransitionDuration,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> handleNextOrComplete([BuildContext? context]) async {
    if (isSubmitting.value) return;
    if (!isLastStep) {
      unawaited(AppHelpers.hapticLight());
      final nextIndex = currentIndex.value + 1;
      currentIndex.value = nextIndex;
      if (pageController.hasClients) {
        await pageController.animateToPage(
          nextIndex,
          duration: AppConstants.pageTransitionDuration,
          curve: Curves.easeOutCubic,
        );
      }
      return;
    }
    await completeOnboarding(context);
  }

  Future<void> skipOnboarding([BuildContext? context]) =>
      completeOnboarding(context);

  Future<void> completeOnboarding([BuildContext? context]) async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    unawaited(AppHelpers.hapticLight());
    try {
      await _repository.setOnboardingCompleted(true);
      hasCompletedOnboarding.value = true;
    } finally {
      isSubmitting.value = false;
    }

    if (context != null && context.mounted) {
      await Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
    } else if (Get.key.currentState != null) {
      await Get.offNamed<void>(AppRoutes.welcome);
    }
  }

  Future<void> replayOnboarding([BuildContext? context]) async {
    await AppHelpers.hapticSelection();
    await _repository.setOnboardingCompleted(false);
    hasCompletedOnboarding.value = false;
    currentIndex.value = 0;
    isSubmitting.value = false;

    if (context != null && context.mounted) {
      await Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    } else if (Get.key.currentState != null) {
      await Get.offNamed<void>(AppRoutes.onboarding);
    }
  }
}

/// Route-level GetX binding for the Onboarding & Welcome flow.
class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<OnboardingRepository>()) {
      Get.lazyPut<OnboardingRepository>(
        () => LocalOnboardingRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<OnboardingGetxController>()) {
      Get.lazyPut<OnboardingGetxController>(
        () => OnboardingGetxController(
          repository: Get.find<OnboardingRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
