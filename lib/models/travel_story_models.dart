import 'website_vertical_models.dart';

class TravelStoryModel {
  const TravelStoryModel({
    required this.id,
    required this.tourId,
    required this.title,
    required this.description,
    required this.location,
    required this.imageAsset,
    required this.durationLabel,
    this.videoUrl,
  });

  final String id;
  final String tourId;
  final String title;
  final String description;
  final String location;
  final String imageAsset;
  final String durationLabel;
  final String? videoUrl;
}

class TourPackageOptionModel {
  const TourPackageOptionModel({
    required this.name,
    required this.accommodation,
    required this.priceAdjustment,
    required this.description,
  });

  final String name;
  final String accommodation;
  final int priceAdjustment;
  final String description;

  int priceFor(WebsiteTourPackage tour) => tour.basePrice + priceAdjustment;
}

class TourDetailsModel {
  const TourDetailsModel({
    required this.id,
    required this.tagline,
    required this.about,
    required this.bestTimeToVisit,
    required this.highlights,
    required this.included,
    required this.excluded,
    required this.galleryAssets,
    required this.packageOptions,
  });

  final String id;
  final String tagline;
  final String about;
  final String bestTimeToVisit;
  final List<String> highlights;
  final List<String> included;
  final List<String> excluded;
  final List<String> galleryAssets;
  final List<TourPackageOptionModel> packageOptions;
}
