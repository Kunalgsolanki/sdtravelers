import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/app_constants.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../controller/onboarding_controller.dart';
import '../repository/onboarding_repository.dart';

/// Post-onboarding welcome hub previewing the SD Travelers Glass + Bento system.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.storageService});

  final LocalStorageService? storageService;

  OnboardingGetxController _resolveController() {
    if (Get.isRegistered<OnboardingGetxController>()) {
      return Get.find<OnboardingGetxController>();
    }
    return Get.put(
      OnboardingGetxController(
        repository: LocalOnboardingRepository(storage: storageService),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final controller = _resolveController();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: Scrollbar(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                  AppSpacing.pageHorizontal,
                  bottomInset + AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const BrandMark.header(),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            AppConstants.appName,
                            style: AppTypography.cardHeading,
                          ),
                        ),
                        AppButton(
                          label: 'Replay',
                          variant: AppButtonVariant.glass,
                          isExpanded: false,
                          height: 40,
                          leadingIcon: Icons.replay_rounded,
                          onPressed: () => controller.replayOnboarding(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.xlBorder,
                        boxShadow: AppShadows.card,
                      ),
                      child: AspectRatio(
                        aspectRatio: AppConstants.welcomeHeroAspectRatio,
                        child: SmoothAssetImage(
                          assetPath: AppConstants.welcomeHeroAsset,
                          fit: BoxFit.cover,
                          borderRadius: AppRadius.xlBorder,
                          semanticLabel: AppConstants.brandTagline,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('ALL-IN-ONE TRAVEL', style: AppTypography.label),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Go somewhere\nunforgettable.',
                      style: AppTypography.heading1,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Flights, stays, trains, buses, and curated escapes — organized smoothly in one modern travel app.',
                      style: AppTypography.body,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: BentoCard(
                            backgroundColor: AppColors.surface,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.flight_takeoff_rounded,
                                  color: AppColors.deepTurquoise,
                                  size: 22,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Flights & Trains',
                                  style: AppTypography.cardHeading,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Instant fare alerts',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: BentoCard(
                            backgroundColor: AppColors.surfaceSubtle,
                            borderColor: AppColors.primaryTurquoise.withValues(
                              alpha: 0.28,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.villa_rounded,
                                  color: AppColors.deepOrange,
                                  size: 22,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Stays & Villas',
                                  style: AppTypography.cardHeading,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Handpicked escapes',
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Continue',
                      trailingIcon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        if (Get.key.currentState != null) {
                          Get.offNamed<void>(AppRoutes.auth);
                        } else {
                          Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.auth);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
