import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../widgets/flights/flight_refine_sheet.dart';
import '../models/flight_models.dart';
import '../repository/flight_repository.dart';

/// GetX controller managing flight search criteria and results sort/filter state.
class FlightSearchController extends GetxController {
  FlightSearchController({FlightSearchRepository? repository})
    : _repository = repository ?? const MockFlightSearchRepository() {
    final cityList = _repository.cities;
    if (cityList.length < 2) {
      throw StateError('Flight search requires at least two configured cities.');
    }
    origin.value = cityList[0];
    destination.value = cityList[1];
    secondDestination.value = cityList.length > 3 ? cityList[3] : cityList.last;
  }

  final FlightSearchRepository _repository;

  // Search form observables
  final Rx<FlightTripType> tripType = FlightTripType.oneWay.obs;
  late final Rx<FlightCity> origin = Rx<FlightCity>(_repository.cities[0]);
  late final Rx<FlightCity> destination = Rx<FlightCity>(_repository.cities[1]);
  late final Rx<FlightCity> secondDestination = Rx<FlightCity>(
    _repository.cities.length > 3
        ? _repository.cities[3]
        : _repository.cities.last,
  );
  final Rx<DateTime> departureDate =
      DateTime.now().add(const Duration(days: 1)).obs;
  final Rxn<DateTime> returnDate = Rxn<DateTime>();
  final Rx<DateTime> secondDepartureDate =
      DateTime.now().add(const Duration(days: 3)).obs;
  final RxInt passengers = 1.obs;
  final Rx<FlightCabinClass> cabinClass = FlightCabinClass.economy.obs;
  final Rx<FlightFareType> fareType = FlightFareType.regular.obs;
  final RxBool gstDetails = false.obs;
  final RxBool flexibleDates = true.obs;
  final RxBool priceProtection = false.obs;

  // Results observables
  final Rx<DateTime> resultsDate =
      DateTime.now().add(const Duration(days: 1)).obs;
  final Rx<FlightSortOption> sortOption = FlightSortOption.cheapest.obs;
  final Rx<FlightFilterState> filters = const FlightFilterState().obs;
  final RxMap<String, List<FlightOffer>> loadedFlights =
      <String, List<FlightOffer>>{}.obs;
  final RxBool isLoadingResults = false.obs;
  final RxnString searchError = RxnString();

  List<FlightCity> get cities => List.unmodifiable(_repository.cities);

  String get travellerSummary {
    final count = passengers.value == 1
        ? '1 adult'
        : '${passengers.value} adults';
    return '$count · ${cabinClass.value.label}';
  }

  String formatSearchDate(DateTime date) =>
      DateFormat('EEE, d MMM').format(date);

  String formatOfferDate(DateTime date) =>
      DateFormat('d MMM yyyy').format(date);

  void setTripType(FlightTripType type) {
    if (tripType.value == type) return;
    tripType.value = type;
    if (type == FlightTripType.roundTrip && returnDate.value == null) {
      returnDate.value = departureDate.value.add(const Duration(days: 3));
    }
  }

  void enableRoundTripReturn() {
    tripType.value = FlightTripType.roundTrip;
    returnDate.value ??= departureDate.value.add(const Duration(days: 3));
  }

  void setCity({
    required FlightCity city,
    required bool isOrigin,
    required bool isSecondLeg,
  }) {
    if (isSecondLeg) {
      secondDestination.value = city;
    } else if (isOrigin) {
      origin.value = city;
    } else {
      destination.value = city;
    }
  }

  void swapCities() {
    final prev = origin.value;
    origin.value = destination.value;
    destination.value = prev;
  }

  void setDate({
    required DateTime date,
    required bool isReturn,
    bool isSecondLeg = false,
  }) {
    if (isSecondLeg) {
      secondDepartureDate.value = date;
    } else if (isReturn) {
      returnDate.value = date;
    } else {
      departureDate.value = date;
      if (returnDate.value != null && returnDate.value!.isBefore(date)) {
        returnDate.value = date.add(const Duration(days: 1));
      }
    }
  }

  void setPassengersAndCabin(int count, FlightCabinClass cabin) {
    passengers.value = count;
    cabinClass.value = cabin;
  }

  void setFareType(FlightFareType fare) => fareType.value = fare;
  void setGstDetails(bool value) => gstDetails.value = value;
  void setFlexibleDates(bool value) => flexibleDates.value = value;
  void setPriceProtection(bool value) => priceProtection.value = value;

  FlightSearchCriteria buildCriteria() {
    final segments = <FlightSegmentSearch>[
      FlightSegmentSearch(
        origin: origin.value,
        destination: destination.value,
        departureDate: departureDate.value,
      ),
      if (tripType.value == FlightTripType.multiCity)
        FlightSegmentSearch(
          origin: destination.value,
          destination: secondDestination.value,
          departureDate: secondDepartureDate.value,
        ),
    ];

    final criteria = FlightSearchCriteria(
      tripType: tripType.value,
      segments: segments,
      returnDate:
          tripType.value == FlightTripType.roundTrip ? returnDate.value : null,
      passengers: passengers.value,
      cabinClass: cabinClass.value,
      fareType: fareType.value,
      gstDetails: gstDetails.value,
      flexibleDates: flexibleDates.value,
      priceProtection: priceProtection.value,
    );
    syncResultsFromCriteria(criteria);
    return criteria;
  }

  void syncResultsFromCriteria(FlightSearchCriteria criteria) {
    resultsDate.value = criteria.firstSegment.departureDate;
    sortOption.value = FlightSortOption.cheapest;
    filters.value = const FlightFilterState();
  }

  Future<void> loadFlightsFor(FlightSearchCriteria criteria) async {
    isLoadingResults.value = true;
    searchError.value = null;
    try {
      final flights = await _repository.searchFlights(criteria);
      loadedFlights[_routeKey(criteria)] = flights;
    } on Object catch (error) {
      searchError.value = 'Could not load flights: $error';
      loadedFlights.remove(_routeKey(criteria));
    } finally {
      isLoadingResults.value = false;
    }
  }

  void setResultsDate(DateTime date) => resultsDate.value = date;
  void setSortOption(FlightSortOption option) => sortOption.value = option;

  void setNonStopOnly(bool nonStopOnly) {
    final nextStops =
        nonStopOnly ? FlightStopFilter.nonStop : FlightStopFilter.all;
    if (filters.value.stops == nextStops) return;
    filters.value = filters.value.copyWith(stops: nextStops);
  }

  void applyFilters(FlightFilterState nextFilters) => filters.value = nextFilters;
  void resetFilters() => filters.value = const FlightFilterState();

  List<FlightOffer> allRouteFlightsFor(FlightSearchCriteria criteria) {
    return loadedFlights[_routeKey(criteria)] ??
        _repository.seedFlightsFor(criteria);
  }

  List<FlightOffer> visibleFlightsFor(FlightSearchCriteria criteria) {
    final flights =
        allRouteFlightsFor(criteria).where(filters.value.matches).toList();
    if (sortOption.value == FlightSortOption.cheapest) {
      flights.sort((a, b) => a.price.compareTo(b.price));
    } else {
      flights.sort(
        (a, b) => durationInMinutes(
          a.duration,
        ).compareTo(durationInMinutes(b.duration)),
      );
    }
    return flights;
  }

  int? lowestFareFor(FlightSearchCriteria criteria) {
    final visible = visibleFlightsFor(criteria);
    if (visible.isEmpty) return null;
    return visible.map((f) => f.price).reduce((a, b) => a < b ? a : b);
  }

  String _routeKey(FlightSearchCriteria criteria) {
    final segment = criteria.firstSegment;
    return '${segment.origin.code}-${segment.destination.code}';
  }

  static int durationInMinutes(String duration) {
    final parts = duration.split(' ');
    final hours = int.parse(parts.first.replaceFirst('h', ''));
    final minutes =
        parts.length > 1 ? int.parse(parts[1].replaceFirst('m', '')) : 0;
    return hours * 60 + minutes;
  }
}

/// Route-level GetX binding for Flight Search & Results.
class FlightSearchBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FlightSearchRepository>()) {
      Get.lazyPut<FlightSearchRepository>(
        () => const MockFlightSearchRepository(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<FlightSearchController>()) {
      Get.lazyPut<FlightSearchController>(
        () => FlightSearchController(
          repository: Get.find<FlightSearchRepository>(),
        ),
        fenix: true,
      );
    }
  }
}
