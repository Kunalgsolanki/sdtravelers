import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/data/travel_story_data.dart';
import 'package:sdtravelers/features/travel_booking/controller/travel_booking_controller.dart';
import 'package:sdtravelers/models/travel_booking_draft.dart';
import 'package:sdtravelers/screens/travel_booking_flow_screen.dart';
import 'package:sdtravelers/widgets/travel_stories/travel_story_card.dart';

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
  test('every story resolves to a configured tour and package pricing', () {
    expect(TravelStoryData.stories, isNotEmpty);
    for (final story in TravelStoryData.stories) {
      final tour = TravelStoryData.tourById(story.id);
      final details = TravelStoryData.detailsByStoryId(story.id);
      expect(tour, isNotNull, reason: story.title);
      expect(details, isNotNull, reason: story.title);
      expect(details!.packageOptions, isNotEmpty, reason: story.title);
      expect(
        details.packageOptions.first.priceFor(tour!),
        tour.basePrice,
        reason: story.title,
      );
    }
  });

  testWidgets('selecting a story card opens that story', (tester) async {
    final story = TravelStoryData.stories.first;
    String? openedId;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TravelStoriesSection(
            stories: [story],
            onOpenStory: (selected) => openedId = selected.id,
            onViewAll: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text(story.title));
    expect(openedId, story.id);
  });

  test('tour party updates traveller count and per-person total', () {
    final provider = TravelBookingController();
    provider.startBooking(
      TravelBookingDraft(
        kind: TravelBookingKind.tour,
        title: 'Test tour',
        subtitle: 'Test destination',
        imageAsset: '',
        totalAmount: 10000,
        summaryLines: const [
          BookingSummaryLine(label: 'Travellers', value: '1 adult'),
        ],
        travelDate: DateTime(2027, 1, 1),
        bookingDetails: const {'Price per person': '₹10,000'},
      ),
    );

    provider.updateTourParty(adults: 2, children: 1);

    expect(provider.activeBooking.value!.travellerCount, 3);
    expect(provider.activeBooking.value!.totalAmount, 30000);
    expect(provider.travellerNames, hasLength(3));
    expect(
      provider.activeBooking.value!.summaryLines.single.value,
      '2 adults · 1 child',
    );
  });

  testWidgets('tour payment remains pending and is not recorded as paid', (
    tester,
  ) async {
    TravelBookingBinding().dependencies();
    final provider = Get.find<TravelBookingController>();
    provider.startBooking(
      TravelBookingDraft(
        kind: TravelBookingKind.tour,
        title: 'Test tour',
        subtitle: 'Test destination',
        imageAsset: '',
        totalAmount: 10000,
        summaryLines: const [],
        travelDate: DateTime(2027, 1, 1),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: const TravelBookingFlowScreen(
          stage: TravelBookingStage.payment,
        ),
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => const TravelBookingFlowScreen(
            stage: TravelBookingStage.paymentPending,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pay securely'));
    await tester.pumpAndSettle();

    expect(find.text('Payment has not been taken'), findsOneWidget);
    expect(provider.activeBooking.value!.paymentStatus, 'Pending');
    expect(provider.confirmedBookings, isEmpty);
  });
}
