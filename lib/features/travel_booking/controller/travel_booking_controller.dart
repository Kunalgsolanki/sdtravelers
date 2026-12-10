import 'dart:math';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../models/travel_booking_models.dart';
import '../repository/travel_booking_repository.dart';

/// GetX controller for non-flight travel product bookings (hotels, buses, trains, tours).
class TravelBookingController extends GetxController {
  TravelBookingController({BookingRepository? bookingRepository})
    : _bookingRepository = bookingRepository ?? LocalBookingRepository();

  final BookingRepository _bookingRepository;

  final RxList<TravelBookingDraft> confirmedBookings =
      <TravelBookingDraft>[].obs;
  final Rxn<TravelBookingDraft> activeBooking = Rxn<TravelBookingDraft>();
  final RxList<String> travellerNames = <String>[].obs;
  final RxString contactName = ''.obs;
  final RxString contactEmail = ''.obs;
  final RxString contactPhone = ''.obs;
  final RxString paymentMethod = 'UPI'.obs;
  final RxBool isProcessingPayment = false.obs;
  final RxBool paymentComplete = false.obs;
  final RxBool termsAccepted = false.obs;
  final RxnString paymentError = RxnString();
  final RxnString loadError = RxnString();

  @override
  void onInit() {
    super.onInit();
    loadConfirmedBookings();
  }

  void startBooking(TravelBookingDraft draft) {
    activeBooking.value = draft;
    final count = draft.travellerCount.clamp(1, 9);
    travellerNames.assignAll(
      List.generate(
        count,
        (index) => index < draft.travellerNames.length
            ? draft.travellerNames[index]
            : '',
      ),
    );
    contactName.value = draft.contactName;
    contactEmail.value = draft.contactEmail;
    contactPhone.value = draft.contactPhone;
    paymentMethod.value =
        draft.paymentMethod.isEmpty ? 'UPI' : draft.paymentMethod;
    isProcessingPayment.value = false;
    paymentComplete.value = false;
    termsAccepted.value = false;
    paymentError.value = null;
  }

  void updateActiveBooking(TravelBookingDraft draft) {
    activeBooking.value = draft;
  }

  void updateTourParty({required int adults, required int children}) {
    final booking = activeBooking.value;
    if (booking == null || booking.kind != TravelBookingKind.tour) return;
    final count = adults + children;
    travellerNames.assignAll(
      List.generate(
        count,
        (index) =>
            index < travellerNames.length ? travellerNames[index] : '',
      ),
    );
    final details = Map<String, String>.from(booking.bookingDetails)
      ..['Adults'] = '$adults'
      ..['Children'] = '$children';
    final lines = booking.summaryLines.map((line) {
      if (line.label == 'Travellers') {
        return BookingSummaryLine(
          label: line.label,
          value:
              '$adults ${adults == 1 ? 'adult' : 'adults'} · '
              '$children ${children == 1 ? 'child' : 'children'}',
        );
      }
      return line;
    }).toList();
    final perPerson =
        int.tryParse(
          (details['Price per person'] ?? '').replaceAll(RegExp(r'\D'), ''),
        ) ??
        booking.totalAmount;
    activeBooking.value = booking.copyWith(
      travellerCount: count,
      travellerNames: List.unmodifiable(travellerNames),
      totalAmount: perPerson * count,
      summaryLines: lines,
      bookingDetails: details,
    );
  }

  void updateTourDate(DateTime date) {
    final booking = activeBooking.value;
    if (booking == null || booking.kind != TravelBookingKind.tour) return;
    activeBooking.value = booking.copyWith(
      travelDate: DateUtils.dateOnly(date),
    );
  }

  void updateTravellerName(int index, String name) {
    if (index < 0 || index >= travellerNames.length) return;
    travellerNames[index] = name;
  }

  void updateContact({String? name, String? email, String? phone}) {
    if (name != null) contactName.value = name;
    if (email != null) contactEmail.value = email;
    if (phone != null) contactPhone.value = phone;
  }

  void selectPaymentMethod(String method) {
    if (paymentMethod.value == method) return;
    paymentMethod.value = method;
  }

  void setTermsAccepted(bool accepted) {
    if (termsAccepted.value == accepted) return;
    termsAccepted.value = accepted;
  }

  Future<void> loadConfirmedBookings() async {
    try {
      confirmedBookings.assignAll(await _bookingRepository.loadBookings());
      loadError.value = null;
    } on Object catch (error) {
      loadError.value = 'Could not load saved travel bookings: $error';
    }
  }

  Future<void> confirmBooking(TravelBookingDraft draft) async {
    if (draft.bookingId.isNotEmpty &&
        confirmedBookings.any(
          (booking) => booking.bookingId == draft.bookingId,
        )) {
      return;
    }
    final updated = [draft, ...confirmedBookings];
    await _bookingRepository.saveBookings(updated);
    confirmedBookings.assignAll(updated);
  }

  Future<void> cancelBooking(String bookingId) async {
    final index = confirmedBookings.indexWhere(
      (booking) => booking.bookingId == bookingId,
    );
    if (index < 0) return;

    final updated = confirmedBookings[index].copyWith(
      status: TravelBookingStatus.cancelled,
    );
    final bookings = List<TravelBookingDraft>.from(confirmedBookings)
      ..[index] = updated;
    await _bookingRepository.saveBookings(bookings);
    confirmedBookings.assignAll(bookings);
    if (activeBooking.value?.bookingId == bookingId) {
      activeBooking.value = updated;
    }
  }

  Future<void> processPayment() async {
    final booking = activeBooking.value;
    if (booking == null) {
      throw StateError('Start a booking before processing payment.');
    }
    if (isProcessingPayment.value) return;

    isProcessingPayment.value = true;
    paymentError.value = null;

    try {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final random = Random.secure();
      final bookingId = 'SD${100000 + random.nextInt(900000)}';
      final confirmed = booking.copyWith(
        travellerNames: List.unmodifiable(travellerNames),
        contactName: contactName.value,
        contactEmail: contactEmail.value,
        contactPhone: contactPhone.value,
        paymentMethod: paymentMethod.value,
        bookingId: bookingId,
        paymentStatus: 'Paid',
      );
      await confirmBooking(confirmed);
      activeBooking.value = confirmed;
      paymentComplete.value = true;
    } on Object catch (error) {
      paymentError.value = 'Payment could not be completed: $error';
      rethrow;
    } finally {
      isProcessingPayment.value = false;
    }
  }

  void completeExternalPayment({
    required String bookingId,
    required String method,
  }) {
    final booking = activeBooking.value;
    if (booking == null) {
      throw StateError('Start a booking before completing payment.');
    }
    activeBooking.value = booking.copyWith(
      travellerNames: List.unmodifiable(travellerNames),
      contactName: contactName.value,
      contactEmail: contactEmail.value,
      contactPhone: contactPhone.value,
      paymentMethod: method,
      bookingId: bookingId,
      paymentStatus: 'Paid',
    );
    paymentComplete.value = true;
  }
}

/// Route-level GetX binding for the Travel Booking flow.
class TravelBookingBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<BookingRepository>()) {
      Get.lazyPut<BookingRepository>(
        () => LocalBookingRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TravelBookingController>()) {
      Get.lazyPut<TravelBookingController>(
        () => TravelBookingController(
          bookingRepository: Get.find<BookingRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
