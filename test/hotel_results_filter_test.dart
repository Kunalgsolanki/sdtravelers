import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/models/hotel_models.dart';
import 'package:sdtravelers/screens/hotel_booking_screens.dart';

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

  final criteria = HotelSearchCriteria(
    destination: 'Goa',
    checkIn: DateTime(2026, 12, 2),
    checkOut: DateTime(2026, 12, 4),
    rooms: 1,
    guests: 2,
  );

  Widget buildScreen() {
    return MaterialApp(home: HotelResultsScreen(criteria: criteria));
  }

  testWidgets('wide results show the hotel filters beside the stays', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('REFINE STAYS'), findsOneWidget);
    expect(find.text('SEARCH PROPERTY'), findsOneWidget);
    expect(find.text('Featured Stays'), findsOneWidget);
  });

  testWidgets('phone results open the filter sheet from the filter button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();

    expect(find.text('SEARCH PROPERTY'), findsNothing);
    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();

    expect(find.text('SEARCH PROPERTY'), findsOneWidget);
  });

  testWidgets('hotel detail tabs scroll to their sections', (tester) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const hotel = Hotel(
      id: 'test-hotel',
      name: 'Coastal Retreat',
      city: 'Goa',
      location: 'Candolim Beach',
      description: 'A relaxing stay near the water.',
      imageAssets: [],
      starRating: 4,
      userRating: 4.8,
      reviewCount: 240,
      pricePerNight: 3200,
      originalPrice: 4000,
      roomType: 'Deluxe',
      amenities: ['Pool', 'Breakfast'],
      propertyType: 'Resort',
      breakfastIncluded: true,
      freeCancellation: true,
      guestCapacity: 2,
      distanceDescription: 'Beachfront',
      isFeatured: true,
      rooms: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HotelDetailsScreen(
          arguments: HotelDetailsArguments(hotel: hotel, criteria: criteria),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Amenities'));
    await tester.pumpAndSettle();

    expect(find.text('Included in your stay'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Included in your stay')).dy,
      lessThan(800),
    );
  });
}
