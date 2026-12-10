import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdtravelers/app/routes.dart';
import 'package:sdtravelers/configs/travel_search_config.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/data/travel_product_search_data.dart';
import 'package:sdtravelers/data/website_verticals_data.dart';
import 'package:sdtravelers/features/flights/controller/flight_booking_controller.dart';
import 'package:sdtravelers/features/travel_booking/controller/travel_booking_controller.dart';
import 'package:sdtravelers/models/travel_booking_draft.dart';
import 'package:sdtravelers/models/travel_product_search.dart';
import 'package:sdtravelers/screens/tabs/explore_tab_screen.dart';
import 'package:sdtravelers/screens/tabs/my_trips_tab_screen.dart';
import 'package:sdtravelers/screens/travel_product_search_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    Get.testMode = true;
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  tearDown(() {
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  test('travel booking draft round-trips the category-specific details', () {
    final draft = TravelBookingDraft(
      kind: TravelBookingKind.train,
      title: 'Intercity Express',
      subtitle: 'Ahmedabad to Udaipur',
      imageAsset: '',
      totalAmount: 1840,
      travelDate: DateTime(2026, 12, 1),
      travellerCount: 2,
      bookingDetails: const {'Train': '12933'},
      summaryLines: const [
        BookingSummaryLine(label: 'Class', value: 'AC 3 Tier'),
      ],
    );

    final restored = TravelBookingDraft.fromJson(draft.toJson());

    expect(restored.kind, TravelBookingKind.train);
    expect(restored.travellerCount, 2);
    expect(restored.bookingDetails['Train'], '12933');
    expect(restored.summaryLines.single.value, 'AC 3 Tier');
    expect(restored.status, TravelBookingStatus.confirmed);
  });

  test('travel booking cancellation is persisted', () async {
    final controller = TravelBookingController();
    final booking = TravelBookingDraft(
      kind: TravelBookingKind.hotel,
      title: 'Ginger Goa',
      subtitle: 'Candolim, Goa',
      imageAsset: '',
      totalAmount: 12168,
      travelDate: DateTime(2026, 12, 12),
      bookingId: 'SD-HTL-898602',
      summaryLines: const [],
    );
    await controller.confirmBooking(booking);

    await controller.cancelBooking(booking.bookingId);

    expect(
      controller.confirmedBookings.single.status,
      TravelBookingStatus.cancelled,
    );
    final restored = TravelBookingController();
    await restored.loadConfirmedBookings();
    expect(
      restored.confirmedBookings.single.status,
      TravelBookingStatus.cancelled,
    );
  });

  testWidgets('trip card opens ticket and can cancel the booking', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    FlightBookingBinding().dependencies();
    TravelBookingBinding().dependencies();
    final travelController = Get.find<TravelBookingController>();
    await travelController.confirmBooking(
      TravelBookingDraft(
        kind: TravelBookingKind.hotel,
        title: 'Ginger Goa',
        subtitle: 'Candolim, Goa',
        imageAsset: 'assets/images/logo.png',
        totalAmount: 12168,
        travelDate: DateTime(2026, 12, 12),
        bookingId: 'SD-HTL-898602',
        summaryLines: const [
          BookingSummaryLine(label: 'Stay dates', value: '12-14 Dec 2026'),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: MyTripsTabScreen(onExplore: () {})),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Flights'));
    await tester.pumpAndSettle();
    expect(find.text('Ginger Goa'), findsNothing);
    await tester.tap(find.text('Hotels'));
    await tester.pumpAndSettle();
    expect(find.text('Ginger Goa'), findsOneWidget);

    await tester.tap(find.text('View E-Ticket'));
    await tester.pumpAndSettle();
    expect(find.text('SD TRAVELERS HOTEL STAY VOUCHER'), findsOneWidget);
    expect(find.text('Ginger Goa'), findsWidgets);

    await tester.tap(find.text('Cancel Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel booking').last);
    await tester.pumpAndSettle();

    expect(
      travelController.confirmedBookings.single.status,
      TravelBookingStatus.cancelled,
    );
    await tester.tap(find.text('Cancelled'));
    await tester.pumpAndSettle();
    expect(find.text('CANCELLED'), findsOneWidget);
  });

  test('bus and train searches produce category-specific options', () {
    final criteria = TravelProductSearchCriteria(
      kind: TravelBookingKind.train,
      origin: 'Ahmedabad Junction',
      destination: 'Udaipur City',
      travelDate: DateTime(2026, 12, 1),
      travelers: 2,
      travelClass: 'AC 3 Tier',
    );

    final results = TravelProductSearchData.search(criteria);

    expect(results, hasLength(3));
    expect(results.first.title, 'Rajdhani Express');
    expect(results.first.details['Class'], 'AC 3 Tier');
    expect(
      results.first.subtitle,
      contains('Ahmedabad Junction to Udaipur City'),
    );
  });

  test('shared controller processes and persists a non-flight booking', () async {
    final controller = TravelBookingController();
    final draft = TravelBookingDraft(
      kind: TravelBookingKind.bus,
      title: 'Shreeji AC Sleeper',
      subtitle: 'Ahmedabad to Udaipur',
      imageAsset: '',
      totalAmount: 1798,
      travelDate: DateTime(2026, 12, 1),
      travellerCount: 2,
      summaryLines: const [],
    );
    controller.startBooking(draft);
    controller.updateTravellerName(0, 'Asha Patel');
    controller.updateTravellerName(1, 'Ravi Patel');
    controller.updateContact(
      name: 'Asha Patel',
      email: 'asha@example.com',
      phone: '9876543210',
    );

    await controller.processPayment();

    expect(controller.paymentComplete.value, isTrue);
    expect(controller.activeBooking.value?.paymentStatus, 'Paid');
    expect(controller.activeBooking.value?.travellerNames, [
      'Asha Patel',
      'Ravi Patel',
    ]);
    expect(controller.confirmedBookings, hasLength(1));
    expect(controller.confirmedBookings.single.kind, TravelBookingKind.bus);
  });

  testWidgets(
    'bus search selects a berth and opens review and passenger details',
    (tester) async {
      TravelBookingBinding().dependencies();
      final bookingController = Get.find<TravelBookingController>();
      await tester.pumpWidget(
        MaterialApp(
          home: const TravelProductSearchScreen(
            product: TravelSearchProduct.buses,
          ),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('search-buses-button')));
      await tester.pumpAndSettle();
      expect(find.text('SD Travelers Royal Coach'), findsOneWidget);

      await tester.tap(find.text('SD Travelers Royal Coach'));
      await tester.pumpAndSettle();
      expect(find.text('Your royal coach'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('bus-coach-hero-image')),
        findsOneWidget,
      );

      await tester.tap(find.text('Choose seats'));
      await tester.pumpAndSettle();
      expect(find.text('Choose your berth'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('L1A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Review & pay'), findsOneWidget);
      expect(find.text('WhatsApp number'), findsOneWidget);
      expect(
        bookingController.activeBooking.value?.bookingDetails['Seat'],
        'L1A',
      );
      expect(bookingController.activeBooking.value?.totalAmount, 1150);

      await tester.enterText(find.byType(TextField).first, 'Kunal Patel');
      await tester.enterText(find.byType(TextField).at(1), '9876543210');
      await tester.ensureVisible(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue to payment'));
      await tester.pumpAndSettle();

      expect(find.text('Secure Payment'), findsOneWidget);
    },
  );

  testWidgets('tour filter icon opens and applies filter options', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ExploreTabScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter tours'));
    await tester.pumpAndSettle();
    expect(find.text('Experience'), findsOneWidget);
    expect(find.text('Destination'), findsOneWidget);
    expect(find.text('Trip duration'), findsOneWidget);
    expect(find.text('Sort by'), findsOneWidget);

    await tester.ensureVisible(find.text('Group Trips').last);
    await tester.tap(find.text('Group Trips').last);
    await tester.ensureVisible(find.text('Vietnam').last);
    await tester.tap(find.text('Vietnam').last);
    await tester.ensureVisible(find.text('Mid (5–7 Days)').last);
    await tester.tap(find.text('Mid (5–7 Days)').last);
    await tester.ensureVisible(find.text('Apply filters'));
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();
    expect(find.text('1 curated trip'), findsOneWidget);
    expect(find.textContaining('Vietnam Icons'), findsOneWidget);
  });

  testWidgets('tour package booking enters the shared booking flow', (
    tester,
  ) async {
    TravelBookingBinding().dependencies();
    final bookingController = Get.find<TravelBookingController>();
    final tour = WebsiteVerticalsData.tours.firstWhere(
      (item) => item.title == 'Kerala Backwaters & Munnar Mist',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: const Scaffold(body: ExploreTabScreen()),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );

    expect(find.text('Curated tours'), findsOneWidget);
    expect(find.text('7 curated trips'), findsOneWidget);
    expect(find.text('Phuket & Krabi Islands'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tour-destination-Kerala')));
    await tester.pumpAndSettle();

    final tourTitle = find.text(tour.title).first;
    await tester.ensureVisible(tourTitle);
    await tester.pumpAndSettle();
    await tester.tap(tourTitle);
    await tester.pumpAndSettle();
    expect(find.text('Your itinerary'), findsOneWidget);
    expect(find.text('Every day,\na new discovery.'), findsOneWidget);

    final dayTwoToggle = find.byTooltip('Expand Day 2');
    await tester.ensureVisible(dayTwoToggle);
    await tester.tap(dayTwoToggle);
    await tester.pumpAndSettle();
    expect(find.text('Eravikulam National Park'), findsOneWidget);

    await tester.tap(find.text('Choose package'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5-Star Luxury & Private Cab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book Package'));
    await tester.pumpAndSettle();

    expect(find.text('Selection & Details'), findsOneWidget);
    expect(find.text(tour.title), findsOneWidget);
    expect(
      bookingController.activeBooking.value?.kind,
      TravelBookingKind.tour,
    );
    expect(
      bookingController.activeBooking.value?.totalAmount,
      tour.basePrice + 11000,
    );
    expect(
      bookingController.activeBooking.value?.summaryLines
          .firstWhere((line) => line.label == 'Stay tier')
          .value,
      '5-Star Luxury & Private Cab',
    );
  });
}
