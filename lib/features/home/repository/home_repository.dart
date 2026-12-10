import '../../../data/home_tab_data.dart';
import '../../../data/website_verticals_data.dart';
import '../models/home_models.dart';

/// Repository contract supplying curated discovery sections for Home & Explore.
abstract interface class DiscoveryRepository {
  List<HomeServiceItem> get services;
  List<WebsiteFareCorridor> get quickFlightCorridors;
  List<WebsiteOfferItem> get websiteOffers;
  List<HomePhotoItem> get airlineStores;
  List<HomePhotoItem> get busOperators;
  List<HomePhotoItem> get hotelBrands;
  List<HomePhotoItem> get hostingBanners;
  List<HomePhotoItem> get destinations;
  List<HomePhotoItem> get stories;
  List<HomeStayItem> get stays;
  HomeOfferData get welcomeOffer;
  List<HomePartnerOfferData> get partnerOffers;
  List<HomeIconItem> get trustItems;
  List<HomeIconItem> get quickBenefits;
  List<HomeIconItem> get discoverMore;
  List<WebsiteReviewItem> get reviews;
  List<WebsiteHotel> get hotels;
  List<WebsiteBusRoute> get buses;
  List<WebsiteTourPackage> get tours;
}

class MockDiscoveryRepository implements DiscoveryRepository {
  const MockDiscoveryRepository();

  @override
  List<HomeServiceItem> get services => HomeTabData.services;
  @override
  List<WebsiteFareCorridor> get quickFlightCorridors =>
      HomeTabData.quickFlightCorridors;
  @override
  List<WebsiteOfferItem> get websiteOffers => HomeTabData.websiteOffers;
  @override
  List<HomePhotoItem> get airlineStores => HomeTabData.airlineStores;
  @override
  List<HomePhotoItem> get busOperators => HomeTabData.busOperators;
  @override
  List<HomePhotoItem> get hotelBrands => HomeTabData.hotelBrands;
  @override
  List<HomePhotoItem> get hostingBanners => HomeTabData.hostingBanners;
  @override
  List<HomePhotoItem> get destinations => HomeTabData.destinations;
  @override
  List<HomePhotoItem> get stories => HomeTabData.stories;
  @override
  List<HomeStayItem> get stays => HomeTabData.stays;
  @override
  HomeOfferData get welcomeOffer => HomeTabData.welcomeOffer;
  @override
  List<HomePartnerOfferData> get partnerOffers => HomeTabData.partnerOffers;
  @override
  List<HomeIconItem> get trustItems => HomeTabData.trustItems;
  @override
  List<HomeIconItem> get quickBenefits => HomeTabData.quickBenefits;
  @override
  List<HomeIconItem> get discoverMore => HomeTabData.discoverMore;
  @override
  List<WebsiteReviewItem> get reviews => HomeTabData.reviews;
  @override
  List<WebsiteHotel> get hotels => WebsiteVerticalsData.hotels;
  @override
  List<WebsiteBusRoute> get buses => WebsiteVerticalsData.buses;
  @override
  List<WebsiteTourPackage> get tours => WebsiteVerticalsData.tours;
}
