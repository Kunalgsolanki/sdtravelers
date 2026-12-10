import 'dart:math';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../auth/repository/auth_repository.dart';
import '../models/flight_models.dart';
import '../repository/flight_repository.dart';
import 'flight_search_controller.dart';

/// GetX controller managing the end-to-end SD Travelers flight booking flow,
/// dynamic fare calculation, lifecycle transitions, and persistent bookings.
class FlightBookingController extends GetxController {
  FlightBookingController({
    FlightBookingRepository? bookingRepository,
    AuthRepository? authRepository,
  }) : _bookingRepository =
           bookingRepository ?? LocalFlightBookingRepository(),
       _authRepository = authRepository ?? LocalAuthRepository();

  final FlightBookingRepository _bookingRepository;
  final AuthRepository _authRepository;

  final Rxn<FlightOffer> selectedFlight = Rxn<FlightOffer>();
  final Rxn<FlightSearchCriteria> criteria = Rxn<FlightSearchCriteria>();
  final RxString originCity = 'New Delhi'.obs;
  final RxString destinationCity = 'Goa'.obs;
  final Rx<DateTime> departureDate =
      DateTime.now().add(const Duration(days: 1)).obs;
  final Rx<FareTier> selectedFare = FareTier.saver.obs;

  final RxList<TravellerDetails> travellers =
      <TravellerDetails>[const TravellerDetails()].obs;
  final Rx<BookingContactDetails> contactDetails =
      const BookingContactDetails().obs;
  final Rx<SeatPreference> seatPreference = SeatPreference.autoAssigned.obs;
  final Rx<MealPreference> mealPreference = MealPreference.none.obs;
  final Rx<BaggagePreference> baggagePreference =
      BaggagePreference.included.obs;
  final RxBool insuranceEnabled = true.obs;
  final RxBool priceLocked = false.obs;
  final Rxn<BookingCoupon> appliedCoupon = Rxn<BookingCoupon>();
  final RxnString couponError = RxnString();
  final RxBool termsAccepted = false.obs;

  final Rx<PaymentMethodType> paymentMethod = PaymentMethodType.upi.obs;
  final Rx<BookingLifecycleStatus> bookingStatus =
      BookingLifecycleStatus.draft.obs;
  final RxString paymentStatus = 'PENDING'.obs;
  final RxnString bookingId = RxnString();
  final RxnString pnr = RxnString();
  final RxnString bookingDate = RxnString();
  final RxnString lastError = RxnString();
  final RxnString bookingsLoadError = RxnString();

  final RxList<FlightBookingRecord> savedBookings = <FlightBookingRecord>[].obs;
  final Rxn<FlightBookingRecord> activeBooking = Rxn<FlightBookingRecord>();

  @override
  void onInit() {
    super.onInit();
    loadSavedBookings();
  }

  bool get isInternational {
    const domestic = {'DEL', 'BOM', 'BLR', 'GOI', 'AMD', 'JAI', 'MAA', 'CCU'};
    final offer = selectedFlight.value;
    if (offer == null) return false;
    return !domestic.contains(offer.originCode) ||
        !domestic.contains(offer.destinationCode);
  }

  int get travellerCount => travellers.length;

  FareBreakdown get fareBreakdown {
    final offer = selectedFlight.value;
    if (offer == null) {
      return const FareBreakdown(
        baseFare: 0,
        taxes: 0,
        seats: 0,
        meals: 0,
        baggage: 0,
        insurance: 0,
        discount: 0,
        total: 0,
      );
    }

    final pax = travellers.length;
    final baseFare = (offer.price + selectedFare.value.extraPerPax) * pax;
    final taxes = (baseFare * 0.14).round();
    final seats = seatPreference.value.pricePerPax * pax;
    final meals = mealPreference.value.pricePerPax * pax;
    final baggage = baggagePreference.value.price;
    final insurance = insuranceEnabled.value ? 349 * pax : 0;
    final lockFee = priceLocked.value ? 199 : 0;
    final subtotal =
        baseFare + taxes + seats + meals + baggage + insurance + lockFee;
    final discount = appliedCoupon.value?.calculateDiscount(subtotal) ?? 0;
    final total = (subtotal - discount).clamp(0, subtotal);

    return FareBreakdown(
      baseFare: baseFare,
      taxes: taxes + lockFee,
      seats: seats,
      meals: meals,
      baggage: baggage,
      insurance: insurance,
      discount: discount,
      total: total,
    );
  }

  int get totalAmount => fareBreakdown.total;

  bool get areTravellersValid =>
      travellers.isNotEmpty && travellers.every((t) => t.isValid);

  bool get canProceedToPayment =>
      selectedFlight.value != null &&
      areTravellersValid &&
      contactDetails.value.isValid &&
      termsAccepted.value;

  Future<void> startBooking({
    required FlightOffer flight,
    required FlightSearchCriteria searchCriteria,
    required DateTime travelDate,
  }) async {
    selectedFlight.value = flight;
    criteria.value = searchCriteria;
    originCity.value = searchCriteria.firstSegment.origin.name;
    destinationCity.value = searchCriteria.firstSegment.destination.name;
    departureDate.value = travelDate;
    selectedFare.value = FareTier.saver;
    seatPreference.value = SeatPreference.autoAssigned;
    mealPreference.value = MealPreference.none;
    baggagePreference.value = BaggagePreference.included;
    insuranceEnabled.value = true;
    priceLocked.value = false;
    appliedCoupon.value = null;
    couponError.value = null;
    termsAccepted.value = false;
    bookingStatus.value = BookingLifecycleStatus.draft;
    paymentStatus.value = 'PENDING';
    bookingId.value = null;
    pnr.value = null;
    bookingDate.value = null;
    lastError.value = null;

    final paxCount = searchCriteria.passengers.clamp(1, 9);
    final generated = List.generate(
      paxCount,
      (_) => TravellerDetails(
        idType: isInternational ? 'Passport' : 'Aadhaar / PAN',
      ),
    );

    final user = await _authRepository.getCurrentUser();
    if (user != null) {
      final parts = user.fullName.trim().split(RegExp(r'\s+'));
      final first = parts.isNotEmpty ? parts.first : '';
      final last = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      generated[0] = generated[0].copyWith(firstName: first, lastName: last);
      contactDetails.value = contactDetails.value.copyWith(
        mobileNumber: user.phone.replaceFirst('+91', '').trim(),
        email: user.email,
      );
    }
    travellers.assignAll(generated);
  }

  Future<void> loadSavedBookings() async {
    try {
      savedBookings.assignAll(await _bookingRepository.loadBookings());
      bookingsLoadError.value = null;
    } on Object catch (error) {
      bookingsLoadError.value = 'Could not load flight bookings: $error';
    }
  }

  void selectFareTier(FareTier tier) => selectedFare.value = tier;

  void addTraveller() {
    if (travellers.length >= 9) return;
    travellers.add(
      TravellerDetails(
        idType: isInternational ? 'Passport' : 'Aadhaar / PAN',
      ),
    );
  }

  void removeTraveller(int index) {
    if (travellers.length <= 1 || index < 0 || index >= travellers.length) {
      return;
    }
    travellers.removeAt(index);
  }

  void updateTraveller(int index, TravellerDetails updated) {
    if (index < 0 || index >= travellers.length) return;
    travellers[index] = updated;
    _syncReviewLifecycle();
  }

  void updateContactDetails(BookingContactDetails updated) {
    contactDetails.value = updated;
    _syncReviewLifecycle();
  }

  void selectSeatPreference(SeatPreference preference) =>
      seatPreference.value = preference;
  void selectMealPreference(MealPreference preference) =>
      mealPreference.value = preference;
  void selectBaggagePreference(BaggagePreference preference) =>
      baggagePreference.value = preference;
  void setInsuranceEnabled(bool enabled) => insuranceEnabled.value = enabled;
  void togglePriceLock() => priceLocked.value = !priceLocked.value;

  void setTermsAccepted(bool accepted) {
    termsAccepted.value = accepted;
    _syncReviewLifecycle();
  }

  void _syncReviewLifecycle() {
    if (bookingStatus.value == BookingLifecycleStatus.confirmed) return;
    if (areTravellersValid && contactDetails.value.isValid) {
      bookingStatus.value = termsAccepted.value
          ? BookingLifecycleStatus.review
          : BookingLifecycleStatus.travellerDetailsCompleted;
    } else {
      bookingStatus.value = BookingLifecycleStatus.draft;
    }
  }

  bool applyCouponCode(String rawCode) {
    final normalized = rawCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      couponError.value = 'Enter a coupon code to apply.';
      return false;
    }

    final match = BookingCoupon.available.where((c) => c.code == normalized);
    if (match.isEmpty) {
      couponError.value = 'Invalid coupon "$normalized". Try SAVE500 or FLY1000.';
      return false;
    }

    final coupon = match.first;
    if (coupon.code == 'FLY1000' && fareBreakdown.baseFare < 5500) {
      couponError.value = 'FLY1000 is valid on base fares of ₹5,500 or more.';
      return false;
    }

    appliedCoupon.value = coupon;
    couponError.value = null;
    return true;
  }

  void removeCoupon() {
    appliedCoupon.value = null;
    couponError.value = null;
  }

  void setPaymentMethod(PaymentMethodType method) =>
      paymentMethod.value = method;

  String? validateBeforePayment() {
    if (selectedFlight.value == null) {
      return 'No flight selected. Please choose a flight first.';
    }
    if (!areTravellersValid) {
      return 'Please complete all required traveller details.';
    }
    if (!contactDetails.value.isValid) {
      return 'Please enter a valid 10-digit mobile number and email.';
    }
    if (!termsAccepted.value) {
      return 'Please agree to the booking terms and cancellation policy.';
    }
    return null;
  }

  void enterPaymentStep() {
    lastError.value = null;
    bookingStatus.value = BookingLifecycleStatus.paymentPending;
    paymentStatus.value = 'PENDING';
  }

  Future<bool> completePayment({bool simulateFailure = false}) async {
    if (bookingStatus.value == BookingLifecycleStatus.paymentProcessing) {
      lastError.value = 'Payment is already in progress.';
      return false;
    }
    final validationError = validateBeforePayment();
    if (validationError != null) {
      lastError.value = validationError;
      return false;
    }

    lastError.value = null;
    bookingStatus.value = BookingLifecycleStatus.paymentProcessing;
    paymentStatus.value = 'PROCESSING';

    if (simulateFailure) {
      bookingStatus.value = BookingLifecycleStatus.paymentFailed;
      paymentStatus.value = 'FAILED';
      lastError.value = 'Payment was declined by your bank. Please retry.';
      return false;
    }

    final random = Random.secure();
    final generatedBookingId = 'SD${100000 + random.nextInt(900000)}';
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final generatedPnr =
        '${letters[random.nextInt(letters.length)]}'
        '${letters[random.nextInt(letters.length)]}'
        '${letters[random.nextInt(letters.length)]}'
        '${100 + random.nextInt(900)}';
    final txId = 'TXN${10000000 + random.nextInt(89999999)}';
    final nowFormatted = DateFormat('d MMM yyyy').format(DateTime.now());
    final travelFormatted = DateFormat('d MMM yyyy').format(departureDate.value);

    final offer = selectedFlight.value!;
    final snapshot = BookedFlightSnapshot.fromOffer(
      offer,
      originCity: originCity.value,
      destinationCity: destinationCity.value,
      cabinClass: criteria.value?.cabinClass.label ?? 'Economy',
    );

    final record = FlightBookingRecord(
      id: generatedBookingId,
      bookingId: generatedBookingId,
      pnr: generatedPnr,
      status: BookingLifecycleStatus.confirmed,
      bookingDate: nowFormatted,
      travelDate: travelFormatted,
      flight: snapshot,
      travellers: List.unmodifiable(travellers),
      contactDetails: contactDetails.value,
      seats: List.generate(
        travellers.length,
        (i) => seatPreference.value == SeatPreference.autoAssigned
            ? 'Auto'
            : '${seatPreference.value.label} (${12 + i}A)',
      ),
      meals: List.filled(travellers.length, mealPreference.value.label),
      baggage: [baggagePreference.value.label],
      fareBreakdown: fareBreakdown,
      payment: BookingPaymentReceipt(
        method: paymentMethod.value.label,
        status: 'SUCCESS',
        transactionId: txId,
      ),
      insuranceIncluded: insuranceEnabled.value,
      couponCode: appliedCoupon.value?.code,
    );

    bookingId.value = generatedBookingId;
    pnr.value = generatedPnr;
    bookingDate.value = nowFormatted;
    paymentStatus.value = 'SUCCESS';
    bookingStatus.value = BookingLifecycleStatus.confirmed;
    activeBooking.value = record;
    savedBookings.assignAll(await _bookingRepository.appendBooking(record));
    return true;
  }

  void selectBookingForTicket(FlightBookingRecord record) {
    activeBooking.value = record;
  }

  Future<void> cancelBooking(String id) async {
    final target = savedBookings.where((b) => b.bookingId == id);
    if (target.isEmpty) return;
    final updated = target.first.copyWith(
      status: BookingLifecycleStatus.cancelled,
    );
    savedBookings.assignAll(await _bookingRepository.updateBooking(updated));
    if (activeBooking.value?.bookingId == id) {
      activeBooking.value = updated;
    }
  }

  Future<void> modifyBookingDate(String id, DateTime newDate) async {
    final target = savedBookings.where((b) => b.bookingId == id);
    if (target.isEmpty) return;
    final updated = target.first.copyWith(
      travelDate: DateFormat('d MMM yyyy').format(newDate),
    );
    savedBookings.assignAll(await _bookingRepository.updateBooking(updated));
    if (activeBooking.value?.bookingId == id) {
      activeBooking.value = updated;
    }
  }
}

/// Route-level GetX binding for the Flight Booking flow.
class FlightBookingBinding extends Bindings {
  @override
  void dependencies() {
    FlightSearchBinding().dependencies();
    if (!Get.isRegistered<FlightBookingRepository>()) {
      Get.lazyPut<FlightBookingRepository>(
        () => LocalFlightBookingRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(() => LocalAuthRepository(), fenix: true);
    }
    if (!Get.isRegistered<FlightBookingController>()) {
      Get.lazyPut<FlightBookingController>(
        () => FlightBookingController(
          bookingRepository: Get.find<FlightBookingRepository>(),
          authRepository: Get.find<AuthRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
