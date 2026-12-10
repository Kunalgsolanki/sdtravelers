import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../travel_booking/controller/travel_booking_controller.dart';
import '../models/hotel_models.dart';
import '../repository/hotel_repository.dart';

/// GetX controller managing hotel search results, filters, and sort state.
class HotelSearchController extends GetxController {
  HotelSearchController({HotelRepository? repository})
    : _repository = repository ?? const MockHotelRepository() {
    allHotels.assignAll(_repository.seedHotels);
  }

  final HotelRepository _repository;

  final RxList<Hotel> allHotels = <Hotel>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  final Rx<HotelSearchCriteria> criteria = HotelSearchCriteria(
    destination: 'Goa',
    checkIn: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1)),
    checkOut: DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 3)),
    rooms: 1,
    guests: 2,
  ).obs;

  final Rx<HotelSort> sort = HotelSort.popularity.obs;
  final RxString query = ''.obs;
  final RxBool freeCancellationOnly = false.obs;
  final RxBool breakfastOnly = false.obs;
  final RxBool featuredOnly = false.obs;
  final RxBool luxuryOnly = false.obs;
  final RxBool poolOnly = false.obs;
  final Rx<HotelPriceRange> priceRange = HotelPriceRange.any.obs;

  List<Hotel> get hotels {
    final currentCriteria = criteria.value;
    final destination = currentCriteria.destination.toLowerCase();
    final q = query.value.trim().toLowerCase();
    final results = allHotels.where((hotel) {
      final matchesDestination =
          destination == 'all destinations' ||
          hotel.city.toLowerCase() == destination;
      final matchesQuery =
          q.isEmpty ||
          hotel.name.toLowerCase().contains(q) ||
          hotel.location.toLowerCase().contains(q) ||
          hotel.city.toLowerCase().contains(q);
      return matchesDestination &&
          matchesQuery &&
          (!freeCancellationOnly.value || hotel.freeCancellation) &&
          (!breakfastOnly.value || hotel.breakfastIncluded) &&
          (!featuredOnly.value || hotel.isFeatured) &&
          (!luxuryOnly.value || hotel.starRating == 5) &&
          (!poolOnly.value ||
              hotel.amenities.any(
                (amenity) => amenity.toLowerCase().contains('pool'),
              )) &&
          priceRange.value.includes(hotel.pricePerNight);
    }).toList();

    switch (sort.value) {
      case HotelSort.popularity:
        results.sort((a, b) {
          final featured = (b.isFeatured ? 1 : 0).compareTo(
            a.isFeatured ? 1 : 0,
          );
          return featured != 0
              ? featured
              : b.userRating.compareTo(a.userRating);
        });
      case HotelSort.lowestPrice:
        results.sort((a, b) => a.pricePerNight.compareTo(b.pricePerNight));
      case HotelSort.highestRating:
        results.sort((a, b) => b.userRating.compareTo(a.userRating));
    }
    return results;
  }

  void startSearch(HotelSearchCriteria nextCriteria) {
    criteria.value = nextCriteria;
    sort.value = HotelSort.popularity;
    query.value = '';
    freeCancellationOnly.value = false;
    breakfastOnly.value = false;
    featuredOnly.value = false;
    luxuryOnly.value = false;
    poolOnly.value = false;
    priceRange.value = nextCriteria.priceRange;
  }

  Future<void> loadHotels(HotelSearchCriteria nextCriteria) async {
    isLoading.value = true;
    error.value = null;
    try {
      allHotels.assignAll(await _repository.searchHotels(nextCriteria));
    } on Object catch (err) {
      allHotels.clear();
      error.value = 'Could not load hotels: $err';
    } finally {
      isLoading.value = false;
    }
  }

  void setQuery(String value) {
    if (query.value == value) return;
    query.value = value;
  }

  void setSort(HotelSort value) {
    if (sort.value == value) return;
    sort.value = value;
  }

  void setFreeCancellationOnly(bool value) {
    if (freeCancellationOnly.value == value) return;
    freeCancellationOnly.value = value;
  }

  void setBreakfastOnly(bool value) {
    if (breakfastOnly.value == value) return;
    breakfastOnly.value = value;
  }

  void setFeaturedOnly(bool value) {
    if (featuredOnly.value == value) return;
    featuredOnly.value = value;
  }

  void setLuxuryOnly(bool value) {
    if (luxuryOnly.value == value) return;
    luxuryOnly.value = value;
  }

  void setPoolOnly(bool value) {
    if (poolOnly.value == value) return;
    poolOnly.value = value;
  }

  void setPriceRange(HotelPriceRange range) {
    if (priceRange.value == range) return;
    priceRange.value = range;
  }
}

/// Route-level GetX binding for Hotels search & details.
class HotelSearchBinding extends Bindings {
  @override
  void dependencies() {
    TravelBookingBinding().dependencies();
    if (!Get.isRegistered<HotelRepository>()) {
      Get.lazyPut<HotelRepository>(
        () => const MockHotelRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<HotelSearchController>()) {
      Get.lazyPut<HotelSearchController>(
        () => HotelSearchController(
          repository: Get.find<HotelRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
