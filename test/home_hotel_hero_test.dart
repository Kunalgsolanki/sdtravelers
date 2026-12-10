import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdtravelers/app/routes.dart';
import 'package:sdtravelers/configs/travel_search_config.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/features/home/widgets/home_hero_sliver.dart';
import 'package:sdtravelers/models/hotel_models.dart';
import 'package:sdtravelers/screens/tabs/home_tab_screen.dart';
import 'package:sdtravelers/screens/travel_product_search_screen.dart';
import 'package:sdtravelers/widgets/parallax_scroll_widgets.dart';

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

  testWidgets('hotel and bus tabs use their supplied hero images', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeTabScreen(onSelectTab: (_) {})),
      ),
    );

    await tester.tap(find.text('Hotels').first);
    await tester.pumpAndSettle();

    Finder heroImage(String assetName) => find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName == assetName,
    );

    expect(
      heroImage('assets/images/home_hotel_hero_sunset.png'),
      findsOneWidget,
    );

    await tester.tap(find.text('Buses').first);
    await tester.pumpAndSettle();

    final busHero = heroImage('assets/images/home_bus_hero_sunset.png');
    expect(busHero, findsOneWidget);
    expect(tester.widget<Image>(busHero).alignment, const Alignment(0, 0.25));
  });

  testWidgets('home screen applies hero parallax transform on scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 892);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeTabScreen(onSelectTab: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WebsiteHeroSliverAppBar), findsOneWidget);
    expect(find.byType(CompactParallaxSearchBar), findsNothing);

    // Scroll down to collapse the search card into the compact pinned bar
    await tester.drag(
      find.byKey(const ValueKey('home-content-list')),
      const Offset(0, -340),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CompactParallaxSearchBar), findsOneWidget);

    // Reverse scroll restores the expanded search card
    await tester.drag(
      find.byKey(const ValueKey('home-content-list')),
      const Offset(0, 340),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CompactParallaxSearchBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'hotel booking landing view shows website sections and opens results with budget filter',
    (tester) async {
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      RouteSettings? openedRoute;

      await tester.pumpWidget(
        MaterialApp(
          home: const TravelProductSearchScreen(
            product: TravelSearchProduct.hotels,
          ),
          onGenerateRoute: (settings) {
            openedRoute = settings;
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const Scaffold(body: Text('Hotel Destination')),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Travel, effortlessly.'), findsOneWidget);
      expect(find.text('Free Breakfast'), findsOneWidget);
      expect(find.byKey(const ValueKey('hotel-landing-scroll')), findsOneWidget);

      await tester.tap(find.text('Any budget'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Under Rs 5,000'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Udaipur').first);
      await tester.pumpAndSettle();

      // Scroll down to verify Brands of the Day & Handpicked Flagship Hotels render cleanly
      await tester.drag(
        find.byKey(const ValueKey('hotel-landing-scroll')),
        const Offset(0, -450),
      );
      await tester.pumpAndSettle();
      expect(find.text('Brands of the Day'), findsOneWidget);
      expect(find.text('Handpicked Flagship Hotels'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('search-hotels-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('search-hotels-button')));
      await tester.pumpAndSettle();

      expect(openedRoute?.name, AppRoutes.hotelResults);
      final criteria = openedRoute?.arguments as HotelSearchCriteria;
      expect(criteria.destination, 'Udaipur');
      expect(criteria.priceRange, HotelPriceRange.under5000);
      expect(tester.takeException(), isNull);
    },
  );
}
