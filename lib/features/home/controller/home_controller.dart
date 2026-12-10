import 'package:get/get.dart';

import '../models/home_models.dart';
import '../repository/home_repository.dart';

/// GetX controller managing the Home shell tab navigation, selected vertical,
/// offer filters, and discovery catalog data.
class HomeController extends GetxController {
  HomeController({DiscoveryRepository? repository, int initialTab = 0})
    : _repository = repository ?? const MockDiscoveryRepository() {
    if (initialTab >= 0 && initialTab < 7) {
      selectedTab.value = initialTab;
      bottomSelected.value = _bottomIndexForTab(initialTab);
    }
  }

  final DiscoveryRepository _repository;

  final RxInt selectedTab = 0.obs;
  final RxInt bottomSelected = 0.obs;
  final Rx<WebsiteVertical> selectedVertical = WebsiteVertical.flights.obs;
  final RxString selectedOfferCategory = 'For you'.obs;

  List<HomeServiceItem> get services => _repository.services;
  List<WebsiteFareCorridor> get quickFlightCorridors =>
      _repository.quickFlightCorridors;
  List<WebsiteOfferItem> get websiteOffers => _repository.websiteOffers;
  List<HomePhotoItem> get airlineStores => _repository.airlineStores;
  List<HomePhotoItem> get busOperators => _repository.busOperators;
  List<HomePhotoItem> get hotelBrands => _repository.hotelBrands;
  List<HomePhotoItem> get hostingBanners => _repository.hostingBanners;
  List<HomePhotoItem> get destinations => _repository.destinations;
  List<HomePhotoItem> get stories => _repository.stories;
  List<HomeStayItem> get stays => _repository.stays;
  HomeOfferData get welcomeOffer => _repository.welcomeOffer;
  List<HomePartnerOfferData> get partnerOffers => _repository.partnerOffers;
  List<HomeIconItem> get trustItems => _repository.trustItems;
  List<HomeIconItem> get quickBenefits => _repository.quickBenefits;
  List<HomeIconItem> get discoverMore => _repository.discoverMore;
  List<WebsiteReviewItem> get reviews => _repository.reviews;
  List<WebsiteHotel> get hotels => _repository.hotels;
  List<WebsiteBusRoute> get buses => _repository.buses;
  List<WebsiteTourPackage> get tours => _repository.tours;

  static int _bottomIndexForTab(int index) => switch (index) {
    0 => 0,
    2 => 1,
    5 => 2,
    6 => 3,
    4 => 4,
    _ => 0,
  };

  static int _tabForBottomIndex(int index, int fallbackTab) => switch (index) {
    0 => 0,
    1 => 2,
    2 => 5,
    3 => 6,
    4 => 4,
    _ => fallbackTab,
  };

  void selectTab(int index) {
    if (selectedTab.value == index) return;
    selectedTab.value = index;
    bottomSelected.value = _bottomIndexForTab(index);
  }

  int tabForBottomItem(int index) => _tabForBottomIndex(index, selectedTab.value);

  void selectVertical(WebsiteVertical vertical) {
    selectedVertical.value = vertical;
  }

  void selectOfferCategory(String category) {
    selectedOfferCategory.value = category;
  }
}

/// Route-level GetX binding for the Home shell and discovery feed.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<DiscoveryRepository>()) {
      Get.lazyPut<DiscoveryRepository>(
        () => const MockDiscoveryRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<HomeController>()) {
      Get.lazyPut<HomeController>(
        () => HomeController(repository: Get.find<DiscoveryRepository>()),
        fenix: true,
      );
    }
  }
}
