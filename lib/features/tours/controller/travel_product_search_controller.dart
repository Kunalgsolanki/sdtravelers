import 'package:get/get.dart';

import '../../travel_booking/controller/travel_booking_controller.dart';
import '../models/tour_models.dart';
import '../repository/travel_product_search_repository.dart';

/// GetX controller for bus/train/product search listings, sort, and filters.
class TravelProductSearchController extends GetxController {
  TravelProductSearchController({TravelProductSearchRepository? repository})
    : _repository = repository ?? const MockTravelProductSearchRepository();

  final TravelProductSearchRepository _repository;

  final RxList<TravelSearchListing> listings = <TravelSearchListing>[].obs;
  final Rxn<TravelProductSearchCriteria> criteria =
      Rxn<TravelProductSearchCriteria>();
  final RxBool isLoading = false.obs;
  final RxBool acOnly = false.obs;
  final RxString sort = 'Top rated'.obs;
  final RxnString error = RxnString();

  List<TravelSearchListing> get visibleListings {
    final currentCriteria = criteria.value;
    final visible = listings.where((listing) {
      if (currentCriteria?.kind != TravelBookingKind.bus || !acOnly.value) {
        return true;
      }
      final type = listing.details['Bus type']?.toLowerCase() ?? '';
      return type.contains('a/c') && !type.contains('non-a/c');
    }).toList();

    if (sort.value == 'Lowest price') {
      visible.sort((a, b) => a.price.compareTo(b.price));
    } else if (currentCriteria?.kind == TravelBookingKind.bus) {
      visible.sort((a, b) {
        final ratingA = double.tryParse(a.details['Rating'] ?? '') ?? 0;
        final ratingB = double.tryParse(b.details['Rating'] ?? '') ?? 0;
        return ratingB.compareTo(ratingA);
      });
    }
    return visible;
  }

  Future<void> search(TravelProductSearchCriteria nextCriteria) async {
    criteria.value = nextCriteria;
    listings.clear();
    sort.value = 'Top rated';
    acOnly.value = false;
    isLoading.value = true;
    error.value = null;
    try {
      listings.assignAll(await _repository.search(nextCriteria));
    } on Object catch (err) {
      error.value = 'Could not load travel options: $err';
    } finally {
      isLoading.value = false;
    }
  }

  void setSort(String value) {
    if (sort.value == value) return;
    sort.value = value;
  }

  void setAcOnly(bool value) {
    if (acOnly.value == value) return;
    acOnly.value = value;
  }
}

/// Route-level GetX binding for Tours & Travel Product Search.
class TravelProductSearchBinding extends Bindings {
  @override
  void dependencies() {
    TravelBookingBinding().dependencies();
    if (!Get.isRegistered<TravelProductSearchRepository>()) {
      Get.lazyPut<TravelProductSearchRepository>(
        () => const MockTravelProductSearchRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TravelProductSearchController>()) {
      Get.lazyPut<TravelProductSearchController>(
        () => TravelProductSearchController(
          repository: Get.find<TravelProductSearchRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
