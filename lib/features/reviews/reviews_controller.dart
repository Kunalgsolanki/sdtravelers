import 'dart:convert';

import 'package:get/get.dart';

import '../../core/services/storage_service.dart';
import '../flights/controller/flight_booking_controller.dart';
import '../travel_booking/controller/travel_booking_controller.dart';
import 'reviews_model.dart';

/// GetX controller managing user trip reviews stored locally in GetStorage.
class ReviewsController extends GetxController {
  ReviewsController({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  static const _storageKey = 'sd_travel_reviews_v1';
  final LocalStorageService _storage;

  final RxList<TravelReview> reviews = <TravelReview>[].obs;

  TravelReview? forBooking(String bookingId) {
    for (final review in reviews) {
      if (review.bookingId == bookingId) return review;
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final raw = await _storage.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        reviews.assignAll(
          decoded.whereType<Map<String, dynamic>>().map(TravelReview.fromJson),
        );
      }
    }
  }

  Future<void> save(TravelReview review) async {
    final index = reviews.indexWhere(
      (item) => item.bookingId == review.bookingId,
    );
    if (index < 0) {
      reviews.insert(0, review);
    } else {
      reviews[index] = review;
    }
    await _persist();
  }

  Future<void> remove(String bookingId) async {
    reviews.removeWhere((review) => review.bookingId == bookingId);
    await _persist();
  }

  Future<void> _persist() async {
    final success = await _storage.saveString(
      _storageKey,
      jsonEncode(reviews.map((review) => review.toJson()).toList()),
    );
    if (!success) throw StateError('Could not save reviews.');
  }
}

/// Route-level GetX binding for the My Reviews screen.
class ReviewsBinding extends Bindings {
  @override
  void dependencies() {
    FlightBookingBinding().dependencies();
    TravelBookingBinding().dependencies();
    if (!Get.isRegistered<ReviewsController>()) {
      Get.lazyPut<ReviewsController>(() => ReviewsController(), fenix: true);
    }
  }
}
