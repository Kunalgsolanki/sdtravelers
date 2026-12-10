import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/home_tab_item.dart';
import '../../theme/app_spacing.dart';
import '../travel_components.dart';

class HostingBannerCarousel extends StatefulWidget {
  const HostingBannerCarousel({
    super.key,
    required this.banners,
    required this.onBannerTap,
  });

  final List<HomePhotoItem> banners;
  final VoidCallback onBannerTap;

  @override
  State<HostingBannerCarousel> createState() => _HostingBannerCarouselState();
}

class _HostingBannerCarouselState extends State<HostingBannerCarousel> {
  static const _autoSlideInterval = Duration(seconds: 4);
  static const _slideDuration = Duration(milliseconds: 450);

  final _pageController = PageController(viewportFraction: 0.88);
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _autoSlideTimer = Timer.periodic(_autoSlideInterval, (_) {
      if (!_pageController.hasClients) return;
      final nextPage = (_pageController.page?.round() ?? 0) + 1;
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
      height: 154,
      child: PageView.builder(
        key: const ValueKey('hosting-banner-list'),
        controller: _pageController,
        padEnds: false,
        physics: const BouncingScrollPhysics(),
        itemBuilder: (context, index) {
          final banner = widget.banners[index % widget.banners.length];
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: TravelPhotoTile(
              imagePath: banner.imagePath,
              title: banner.title,
              subtitle: banner.subtitle,
              height: 154,
              badge: banner.badge,
              badgeIcon: banner.badgeIcon,
              onTap: widget.onBannerTap,
            ),
          );
        },
      ),
    );
  }
}
