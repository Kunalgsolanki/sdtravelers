import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../core/utils/app_constants.dart';
import '../../../services/storage_service.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../controller/onboarding_controller.dart';
import '../models/onboarding_step_model.dart';
import '../repository/onboarding_repository.dart';

class _LegacyStorageRepo implements OnboardingRepository {
  const _LegacyStorageRepo(this.legacy);
  final StorageService legacy;

  @override
  Future<bool> hasCompletedOnboarding() => legacy.hasCompletedOnboarding();

  @override
  Future<void> setOnboardingCompleted(bool completed) =>
      legacy.setOnboardingCompleted(completed);
}

/// Three-step visual onboarding flow managed by GetX.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.storageService});

  final StorageService? storageService;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final OnboardingGetxController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    if (widget.storageService != null) {
      _ownsController = true;
      _controller = OnboardingGetxController(
        repository: _LegacyStorageRepo(widget.storageService!),
      )..onInit();
    } else if (Get.isRegistered<OnboardingGetxController>()) {
      _controller = Get.find<OnboardingGetxController>();
    } else {
      OnboardingBinding().dependencies();
      _controller = Get.find<OnboardingGetxController>();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.onClose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomViewPadding = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: Obx(() {
              final currentStep = _controller.currentStep;
              final isSubmitting = _controller.isSubmitting.value;
              final currentIndex = _controller.currentIndex.value;

              return Column(
                children: [
                  _OnboardingHeader(
                    onSkip: isSubmitting
                        ? null
                        : () => _controller.skipOnboarding(context),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller.pageController,
                      itemCount: _controller.stepCount,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: _controller.onPageChanged,
                      itemBuilder: (context, index) {
                        return _OnboardingPageContent(
                          step: _controller.steps[index],
                        );
                      },
                    ),
                  ),
                  _OnboardingBottomControls(
                    stepCount: _controller.stepCount,
                    currentIndex: currentIndex,
                    currentStep: currentStep,
                    isSubmitting: isSubmitting,
                    bottomInset: bottomViewPadding,
                    onStepTap: _controller.jumpToPage,
                    onPrimaryPressed: () =>
                        _controller.handleNextOrComplete(context),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({required this.onSkip});

  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.md,
        AppSpacing.pageHorizontal,
        AppSpacing.base,
      ),
      child: Row(
        children: [
          const BrandMark.header(),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              AppConstants.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardHeading,
            ),
          ),
          Semantics(
            button: true,
            label: 'Skip onboarding',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onSkip,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppConstants.minTouchTarget,
                  minHeight: 40,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Skip',
                    style: AppTypography.body.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPageContent extends StatelessWidget {
  const _OnboardingPageContent({required this.step});

  final OnboardingStepModel step;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = math.max(0.0, constraints.maxWidth - AppSpacing.lg * 2);
        const reservedCopyHeight = 196.0;
        final isVeryShort = constraints.maxHeight < 340;

        if (isVeryShort) {
          return Scrollbar(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: SizedBox(
                      height: 180,
                      child: AspectRatio(
                        aspectRatio: AppConstants.heroAspectRatio,
                        child: _HeroImageCard(step: step),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _StepCopyBlock(step: step),
                  const SizedBox(height: AppSpacing.base),
                ],
              ),
            ),
          );
        }

        final naturalHeroHeight = maxW / AppConstants.heroAspectRatio;
        final maxAvailableHeroHeight = math.max(
          140.0,
          constraints.maxHeight - reservedCopyHeight,
        );
        final heroHeight = math.min(naturalHeroHeight, maxAvailableHeroHeight);
        final heroWidth = heroHeight * AppConstants.heroAspectRatio;

        return Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: SizedBox(
                  width: heroWidth,
                  height: heroHeight,
                  child: _HeroImageCard(step: step),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Flexible(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _StepCopyBlock(step: step),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroImageCard extends StatelessWidget {
  const _HeroImageCard({required this.step});

  final OnboardingStepModel step;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlBorder,
        boxShadow: AppShadows.card,
      ),
      child: SmoothAssetImage(
        assetPath: step.imageAsset,
        fit: BoxFit.cover,
        borderRadius: AppRadius.xlBorder,
        semanticLabel: '${step.locationLabel}: ${step.heroTagline}',
      ),
    );
  }
}

class _StepCopyBlock extends StatelessWidget {
  const _StepCopyBlock({required this.step});

  final OnboardingStepModel step;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final inner = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(step.eyebrow, style: AppTypography.label),
            const SizedBox(height: AppSpacing.sm),
            Text(step.title, style: AppTypography.heading1),
            const SizedBox(height: AppSpacing.md),
            Text(step.description, style: AppTypography.body),
          ],
        );

        if (constraints.maxHeight.isFinite && constraints.maxHeight < 300) {
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: inner,
          );
        }
        return inner;
      },
    );
  }
}

class _OnboardingBottomControls extends StatelessWidget {
  const _OnboardingBottomControls({
    required this.stepCount,
    required this.currentIndex,
    required this.currentStep,
    required this.isSubmitting,
    required this.bottomInset,
    required this.onStepTap,
    required this.onPrimaryPressed,
  });

  final int stepCount;
  final int currentIndex;
  final OnboardingStepModel currentStep;
  final bool isSubmitting;
  final double bottomInset;
  final ValueChanged<int> onStepTap;
  final VoidCallback onPrimaryPressed;

  @override
  Widget build(BuildContext context) {
    final effectiveBottomPadding = math.max(
      AppSpacing.lg,
      bottomInset + AppSpacing.md,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        effectiveBottomPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OnboardingPageIndicator(
            count: stepCount,
            currentIndex: currentIndex,
            onStepTap: onStepTap,
          ),
          const SizedBox(height: AppSpacing.ml),
          AppButton(
            label: currentStep.ctaLabel,
            trailingIcon: Icons.arrow_forward_rounded,
            isLoading: isSubmitting,
            onPressed: onPrimaryPressed,
          ),
          const SizedBox(height: AppSpacing.md),
          AnimatedSwitcher(
            duration: AppConstants.microDuration,
            child: Text(
              currentStep.footerCaption,
              key: ValueKey(currentStep.id),
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}
