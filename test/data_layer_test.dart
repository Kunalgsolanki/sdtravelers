import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/features/auth/controller/auth_controller.dart';
import 'package:sdtravelers/models/flight_search_models.dart';
import 'package:sdtravelers/models/hotel_models.dart';
import 'package:sdtravelers/models/user_model.dart';
import 'package:sdtravelers/models/travel_booking_draft.dart';
import 'package:sdtravelers/models/travel_product_search.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  tearDown(() {
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  test('flight search criteria round-trip through JSON', () {
    final criteria = FlightSearchCriteria(
      tripType: FlightTripType.roundTrip,
      segments: [
        FlightSegmentSearch(
          origin: const FlightCity(
            name: 'New Delhi',
            code: 'DEL',
            airport: 'Indira Gandhi International Airport',
            state: 'Delhi',
          ),
          destination: const FlightCity(
            name: 'Goa',
            code: 'GOI',
            airport: 'Manohar International Airport',
            state: 'Goa',
          ),
          departureDate: DateTime(2026, 12, 1),
        ),
      ],
      returnDate: DateTime(2026, 12, 5),
      passengers: 2,
      cabinClass: FlightCabinClass.business,
      fareType: FlightFareType.student,
      gstDetails: true,
    );

    final restored = FlightSearchCriteria.fromJson(criteria.toJson());

    expect(restored.tripType, FlightTripType.roundTrip);
    expect(restored.firstSegment.origin.code, 'DEL');
    expect(restored.firstSegment.departureDate, DateTime(2026, 12, 1));
    expect(restored.passengers, 2);
    expect(restored.cabinClass, FlightCabinClass.business);
    expect(restored.gstDetails, isTrue);
  });

  test('travel listings retain details through JSON parsing', () {
    final listing = TravelSearchListing(
      id: 'bus-1',
      title: 'Royal Coach',
      subtitle: 'Delhi to Goa',
      imageAsset: 'coach.png',
      price: 1200,
      details: const {'Rating': '4.9', 'Bus type': 'A/C Sleeper'},
    );

    final restored = TravelSearchListing.fromJson(listing.toJson());

    expect(restored.id, listing.id);
    expect(restored.price, listing.price);
    expect(restored.details, listing.details);
    expect(TravelBookingKind.bus.name, 'bus');
  });

  test('hotel search criteria round-trip through JSON', () {
    final criteria = HotelSearchCriteria(
      destination: 'Goa',
      checkIn: DateTime(2026, 12, 1),
      checkOut: DateTime(2026, 12, 4),
      rooms: 2,
      guests: 3,
    );

    final restored = HotelSearchCriteria.fromJson(criteria.toJson());

    expect(restored.destination, 'Goa');
    expect(restored.nights, 3);
    expect(restored.rooms, 2);
    expect(restored.guests, 3);
  });

  test('auth controller persists and restores the active session', () async {
    final controller = AuthController();
    const user = AuthUser(
      phone: '+91 98765 43210',
      fullName: 'Rahul Sharma',
      email: 'rahul@example.com',
    );

    await controller.registerAndLogin(user);
    final restoredController = AuthController();
    await restoredController.loadCurrentUser();

    expect(restoredController.currentUser.value?.fullName, 'Rahul Sharma');
    await restoredController.signOut();
    expect(restoredController.currentUser.value, isNull);

    final storage = GetStorageService();
    expect(await storage.getString('sd_current_user'), isNull);
    expect(
      await storage.getString('sd_registered_users'),
      contains('rahul@example.com'),
    );
    final returningUser = await restoredController.loginExistingUser(user.phone);
    expect(returningUser?.fullName, 'Rahul Sharma');
  });

  test('auth controller exposes malformed stored session errors', () async {
    await GetStorageService().saveString('sd_current_user', '{invalid');
    final controller = AuthController();

    await controller.loadCurrentUser();

    expect(controller.currentUser.value, isNull);
    expect(controller.error.value, contains('FormatException'));
  });
}
