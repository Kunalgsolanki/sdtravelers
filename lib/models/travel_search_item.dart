import '../utils/constants.dart';

class TravelSearchItem {
  const TravelSearchItem({
    required this.title,
    required this.subtitle,
    required this.category,
    required this.price,
    required this.imageAsset,
  });

  final String title;
  final String subtitle;
  final String category;
  final String price;
  final String imageAsset;

  bool matches(String query) {
    final terms = query.toLowerCase().trim().split(RegExp(r'\s+'));
    final searchableText = '$title $subtitle $category'.toLowerCase();
    return terms.every((term) => term.isEmpty || searchableText.contains(term));
  }

  static const mockResults = [
    TravelSearchItem(
      title: 'Goa, India',
      subtitle: 'Beach escapes · Hotels and flights',
      category: 'Destinations',
      price: 'Explore from ₹3,499',
      imageAsset: AppConstants.onboardingHero2,
    ),
    TravelSearchItem(
      title: 'Bali, Indonesia',
      subtitle: 'Island stays · Flights',
      category: 'Destinations',
      price: 'Explore from ₹24,500',
      imageAsset: AppConstants.onboardingHero1,
    ),
    TravelSearchItem(
      title: 'Hotel Gomti',
      subtitle: 'Dwarka · Free cancellation',
      category: 'Hotels',
      price: '₹2,363 / night',
      imageAsset: AppConstants.onboardingHero2,
    ),
    TravelSearchItem(
      title: 'Dwarka to Somnath',
      subtitle: 'Bus · AC sleeper · 6h 20m',
      category: 'Buses',
      price: 'From ₹699',
      imageAsset: AppConstants.welcomeHeroAsset,
    ),
    TravelSearchItem(
      title: 'Swiss Alps scenic rail',
      subtitle: 'Mountain views · 2-day pass',
      category: 'Trains',
      price: 'From ₹5,200',
      imageAsset: AppConstants.onboardingHero3,
    ),
    TravelSearchItem(
      title: 'Etihad Airways',
      subtitle: 'International flights · Special fares',
      category: 'Flights',
      price: 'View current fares',
      imageAsset: AppConstants.onboardingHero1,
    ),
    TravelSearchItem(
      title: 'Dwarka family homestay',
      subtitle: '2 bedrooms · Near the coast',
      category: 'Homestays',
      price: 'From ₹1,800 / night',
      imageAsset: AppConstants.welcomeHeroAsset,
    ),
  ];
}
