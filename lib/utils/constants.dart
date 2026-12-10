/// Centralized asset paths, route identifiers, and layout constants.
abstract final class AppConstants {
  static const String appName = 'SD Travelers';
  static const String companySubtitle = 'SAFE DRIVE TRAVELS INDIA';
  static const String splashCompanyLabel = 'SAFE DRIVE TRAVELS';
  static const String splashTagline =
      'Sunset beaches, seamless flights &\nhandpicked luxury stays.';
  static const String brandTagline = 'A world of good journeys.';
  static const String brandFooterTagline = 'YOUR NEXT STORY STARTS HERE';

  // Bundled brand & website assets
  static const String brandMarkAsset = 'assets/images/logo.png';
  static const String brandMarkFallbackAsset = 'assets/images/brand_mark.jpg';
  static const String homeTravelHeroLightAsset =
      'assets/images/home_travel_hero_light.png';
  static const String homeTravelHeroDarkAsset =
      'assets/images/home_travel_hero_dark.png';
  static const String homeHotelHeroAsset =
      'assets/images/home_hotel_hero_sunset.png';
  static const String homeBusHeroAsset =
      'assets/images/home_bus_hero_sunset.png';
  static const String homeToursHeroAsset = 'assets/images/home_tours_hero.png';
  static const String footerPanoramaAsset = 'assets/images/footer-panorama.jpg';
  static const String splashBackgroundImage =
      'assets/images/splash_background_image.jpeg';

  // Onboarding assets
  static const String onboardingHero1 = 'assets/images/Hero.png';
  static const String onboardingHero2 = 'assets/images/Hero (1).png';
  static const String onboardingHero3 = 'assets/images/Hero (2).png';
  static const String welcomeHeroAsset =
      'assets/images/Go somewhere unforgettable.png';

  // Website Unsplash photography (bundled locally for offline-first reliability)
  static const String photoFlightWing =
      'assets/images/photo-1436491865332-7a61a109cc05.jpg';
  static const String photoBeachHero =
      'assets/images/photo-1507525428034-b723cf961d3e.jpg';
  static const String photoDubaiSkyline =
      'assets/images/photo-1512453979798-5ea266f8880c.jpg';
  static const String photoTravelMountain =
      'assets/images/photo-1518457607834-6e8d80c183c5.jpg';
  static const String photoVietnamBay =
      'assets/images/photo-1528127269322-539801943592.jpg';
  static const String photoBaliTemple =
      'assets/images/photo-1537996194471-e657df975ab4.jpg';
  static const String photoHimalayaNepal =
      'assets/images/photo-1544735716-392fe2489ffa.jpg';
  static const String photoResortPool =
      'assets/images/photo-1566073771259-6a8506099945.jpg';
  static const String photoLuxuryVilla =
      'assets/images/photo-1571896349842-33c89424de2d.jpg';
  static const String photoSriLankaTrain =
      'assets/images/photo-1578662996442-48f60103fc96.jpg';
  static const String photoKashmirValley =
      'assets/images/photo-1595815771614-ade9d652a65d.jpg';
  static const String photoKeralaBackwaters =
      'assets/images/photo-1602216056096-3b40cc0c9944.jpg';

  static const List<String> preloadAssets = [
    brandMarkAsset,
    splashBackgroundImage,
    onboardingHero1,
    onboardingHero2,
    onboardingHero3,
    welcomeHeroAsset,
    photoFlightWing,
    photoBeachHero,
  ];

  // Storage keys
  static const String onboardingCompletedKey = 'sd_onboarding_completed_v1';
  static const String recentSearchesKey = 'sd_recent_searches_v1';

  // Responsive bounds & hero ratios
  static const double heroAspectRatio = 354 / 400;
  static const double welcomeHeroAspectRatio = 354 / 330;
  static const double maxContentWidth = 460;
  static const double ctaHeight = 54;
  static const double minTouchTarget = 48;

  // Animation timings
  static const Duration splashMinDuration = Duration(milliseconds: 1600);
  static const Duration pageTransitionDuration = Duration(milliseconds: 320);
  static const Duration microDuration = Duration(milliseconds: 220);
}
