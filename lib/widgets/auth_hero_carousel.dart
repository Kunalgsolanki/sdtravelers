import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../utils/constants.dart';
import 'brand_mark.dart';
import 'smooth_asset_image.dart';

/// Displays the auth hero slides and advances them automatically in a loop.
class AuthHeroCarousel extends StatefulWidget {
  const AuthHeroCarousel({super.key});

  @override
  State<AuthHeroCarousel> createState() => _AuthHeroCarouselState();
}

class _AuthHeroCarouselState extends State<AuthHeroCarousel> {
  static const _heroImages = [
    AppConstants.onboardingHero1,
    AppConstants.onboardingHero2,
    AppConstants.onboardingHero3,
  ];
  static const _autoSlideInterval = Duration(seconds: 4);
  static const _slideDuration = Duration(milliseconds: 450);

  final _pageController = PageController();
  Timer? _autoSlideTimer;
  int _currentHeroPage = 0;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(_autoSlideInterval, (_) {
      if (!_pageController.hasClients) return;
      final nextPage = (_pageController.page?.round() ?? _currentHeroPage) + 1;
      _pageController.animateToPage(
        nextPage,
        duration: _slideDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 224,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentHeroPage = index % _heroImages.length;
              });
            },
            itemBuilder: (context, index) {
              final imageIndex = index % _heroImages.length;
              return SmoothAssetImage(
                assetPath: _heroImages[imageIndex],
                fit: BoxFit.cover,
                borderRadius: BorderRadius.zero,
                semanticLabel: 'SD Travelers destination ${imageIndex + 1}',
              );
            },
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x6607192B),
                    Color(0x00102132),
                    Color(0xCC07192B),
                  ],
                  stops: [0, 0.42, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.base,
            right: AppSpacing.base,
            child: Row(
              children: [
                const BrandMark.header(),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  AppConstants.appName,
                  style: AppTypography.cardHeading.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepOrange,
                    borderRadius: AppRadius.smallBorder,
                  ),
                  child: Text(
                    'BIZ',
                    style: AppTypography.label.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: 42,
            child: IgnorePointer(
              child: Text(
                'Book your 1st International\ntrip on SD Travelers',
                style: AppTypography.heading3.copyWith(
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            bottom: AppSpacing.base,
            child: IgnorePointer(
              child: Row(
                children: List.generate(_heroImages.length, (index) {
                  final isSelected = index == _currentHeroPage;
                  return AnimatedContainer(
                    duration: AppConstants.microDuration,
                    width: isSelected ? 20 : 6,
                    height: 4,
                    margin: const EdgeInsets.only(right: AppSpacing.xs),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.deepOrange
                          : Colors.white.withValues(alpha: 0.72),
                      borderRadius: AppRadius.pillBorder,
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
