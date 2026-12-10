import '../models/travel_story_models.dart';
import '../models/website_vertical_models.dart';
import '../utils/constants.dart';
import 'website_verticals_data.dart';

abstract final class TravelStoryData {
  static const _packageOptions = <TourPackageOptionModel>[
    TourPackageOptionModel(
      name: 'Standard',
      accommodation: '3-star curated stays',
      priceAdjustment: 0,
      description: 'Comfortable stays and essential transfers.',
    ),
    TourPackageOptionModel(
      name: 'Premium',
      accommodation: '4-star boutique resorts',
      priceAdjustment: 4500,
      description: 'Handpicked resorts with added comfort.',
    ),
    TourPackageOptionModel(
      name: 'Luxury',
      accommodation: '5-star stays and private cab',
      priceAdjustment: 11000,
      description: 'Premium stays with private cab.',
    ),
  ];

  static const stories = <TravelStoryModel>[
    TravelStoryModel(
      id: 'kashmir-sunrise-trails',
      tourId: 'paradise-kashmir-gulmarg-pahalgam',
      title: 'Himalayan Sunrise Trails',
      description:
          'Curated mountain escapes through quiet valleys and alpine meadows.',
      location: 'Kashmir, India',
      imageAsset: AppConstants.photoKashmirValley,
      durationLabel: '5 Nights / 6 Days',
    ),
    TravelStoryModel(
      id: 'kerala-backwater-retreat',
      tourId: 'kerala-backwaters-munnar',
      title: 'Kerala Backwater Retreat',
      description:
          'Slow journeys through tea country, spice trails and calm waterways.',
      location: 'Kerala, India',
      imageAsset: AppConstants.photoKeralaBackwaters,
      durationLabel: '4 Nights / 5 Days',
    ),
    TravelStoryModel(
      id: 'bali-private-escape',
      tourId: 'bali-ubud-nusa-penida',
      title: 'Bali Private Escape',
      description: 'Temple visits, island scenery and time to unwind in Ubud.',
      location: 'Bali, Indonesia',
      imageAsset: AppConstants.photoBaliTemple,
      durationLabel: '5 Nights / 6 Days',
    ),
    TravelStoryModel(
      id: 'sri-lanka-scenic-rail',
      tourId: 'amazing-sri-lanka',
      title: 'Sri Lanka Scenic Rail',
      description:
          'A coast-to-highlands journey with heritage stops along the way.',
      location: 'Sri Lanka',
      imageAsset: AppConstants.photoSriLankaTrain,
      durationLabel: '6 Nights / 7 Days',
    ),
    TravelStoryModel(
      id: 'vietnam-coastal-icons',
      tourId: 'vietnam-icons-hanoi-danang',
      title: 'Vietnam Coastal Icons',
      description:
          'Old-quarter walks, a Ha Long Bay cruise and central Vietnam.',
      location: 'Vietnam',
      imageAsset: AppConstants.photoVietnamBay,
      durationLabel: '6 Nights / 7 Days',
    ),
  ];

  static final Map<String, TourDetailsModel> detailsById = {
    'kashmir-sunrise-trails': TourDetailsModel(
      id: 'kashmir-sunrise-trails',
      tagline:
          'Discover breathtaking mountain landscapes and peaceful valleys.',
      about: 'Follow a configured route through Srinagar, Gulmarg and Pahalgam. The itinerary combines lake views, meadow scenery, gardens and time in the old city.',
      bestTimeToVisit: 'March to October',
      highlights: const [
        'Sunset Shikara ride on Dal Lake',
        'Gulmarg meadows and Gondola area',
        'Pampore saffron fields',
        'Betaab, Aru and Baisaran valleys',
        'Mughal gardens and Srinagar old city',
      ],
      included: const [
        'The sightseeing listed in the configured itinerary',
        'Accommodation according to the selected package tier',
      ],
      excluded: const [
        'Personal expenses',
        'Optional activities not listed in the itinerary',
        'Travel insurance',
      ],
      galleryAssets: const [
        AppConstants.photoKashmirValley,
        AppConstants.photoHimalayaNepal,
        AppConstants.photoTravelMountain,
      ],
      packageOptions: _packageOptions,
    ),
    'kerala-backwater-retreat': TourDetailsModel(
      id: 'kerala-backwater-retreat',
      tagline: 'A restful mix of tea gardens, spice country and backwaters.',
      about: 'Travel from Kochi to Munnar and Thekkady before a private houseboat cruise in Alleppey. The configured itinerary ends with a Fort Kochi heritage walk.',
      bestTimeToVisit: 'September to March',
      highlights: const [
        'Munnar tea gardens',
        'Eravikulam National Park',
        'Thekkady spice trails and Periyar Lake',
        'Alleppey houseboat cruise',
        'Fort Kochi heritage walk',
      ],
      included: const [
        'The sightseeing listed in the configured itinerary',
        'Accommodation according to the selected package tier',
      ],
      excluded: const [
        'Personal expenses',
        'Optional activities not listed in the itinerary',
        'Travel insurance',
      ],
      galleryAssets: const [
        AppConstants.photoKeralaBackwaters,
        AppConstants.photoBeachHero,
        AppConstants.photoResortPool,
      ],
      packageOptions: _packageOptions,
    ),
    'bali-private-escape': TourDetailsModel(
      id: 'bali-private-escape',
      tagline: 'Island temples, green terraces and room to slow down.',
      about: 'Explore Ubud, Kintamani, Nusa Penida and Seminyak with the activities already listed in the configured Bali itinerary.',
      bestTimeToVisit: 'April to October',
      highlights: const [
        'Kintamani volcano and Tegalalang rice terraces',
        'Nusa Penida island tour',
        'Uluwatu sunset and Kecak dance',
        'Benoa water sports',
        'Balinese spa relaxation',
      ],
      included: const [
        'The sightseeing listed in the configured itinerary',
        'Accommodation according to the selected package tier',
      ],
      excluded: const [
        'Personal expenses',
        'Optional activities not listed in the itinerary',
        'Travel insurance',
      ],
      galleryAssets: const [
        AppConstants.photoBaliTemple,
        AppConstants.photoLuxuryVilla,
        AppConstants.photoBeachHero,
      ],
      packageOptions: _packageOptions,
    ),
    'sri-lanka-scenic-rail': TourDetailsModel(
      id: 'sri-lanka-scenic-rail',
      tagline: 'A scenic rail and coast itinerary through Sri Lanka.',
      about: 'This configured route links Colombo, Kandy, Nuwara Eliya and Bentota with heritage visits, a scenic train ride and coastal time.',
      bestTimeToVisit: 'December to April',
      highlights: const [
        'Kandy heritage tour',
        'Scenic train toward Nuwara Eliya',
        'Tea estates and the southern coast',
        'Madu River safari',
        'Galle Dutch Fort and Colombo city',
      ],
      included: const [
        'The sightseeing listed in the configured itinerary',
        'Accommodation according to the selected package tier',
      ],
      excluded: const [
        'Personal expenses',
        'Optional activities not listed in the itinerary',
        'Travel insurance',
      ],
      galleryAssets: const [
        AppConstants.photoSriLankaTrain,
        AppConstants.photoTravelMountain,
        AppConstants.photoBeachHero,
      ],
      packageOptions: _packageOptions,
    ),
    'vietnam-coastal-icons': TourDetailsModel(
      id: 'vietnam-coastal-icons',
      tagline:
          'From Hanoi’s old quarter to bays, bridges and lantern-lit streets.',
      about: 'See the places named in the configured Vietnam itinerary: Hanoi, Ha Long Bay, Da Nang and Hoi An.',
      bestTimeToVisit: 'February to April',
      highlights: const [
        'Hanoi Old Quarter and Train Street',
        'Ha Long Bay overnight cruise',
        'Ba Na Hills and Golden Hand Bridge',
        'Hoi An lantern town',
        'Marble Mountains and Dragon Bridge',
      ],
      included: const [
        'The sightseeing listed in the configured itinerary',
        'Accommodation according to the selected package tier',
      ],
      excluded: const [
        'Personal expenses',
        'Optional activities not listed in the itinerary',
        'Travel insurance',
      ],
      galleryAssets: const [
        AppConstants.photoVietnamBay,
        AppConstants.photoDubaiSkyline,
        AppConstants.photoBeachHero,
      ],
      packageOptions: _packageOptions,
    ),
  };

  static TravelStoryModel? storyById(String id) {
    for (final story in stories) {
      if (story.id == id) return story;
    }
    return null;
  }

  static TourDetailsModel? detailsByStoryId(String id) => detailsById[id];

  static WebsiteTourPackage? tourById(String id) {
    final story = storyById(id);
    if (story == null) return null;
    for (final tour in WebsiteVerticalsData.tours) {
      if (tour.id == story.tourId) return tour;
    }
    return null;
  }
}
