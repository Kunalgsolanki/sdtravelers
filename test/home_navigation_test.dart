import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sdtravelers/app/routes.dart';
import 'package:sdtravelers/configs/travel_search_config.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/data/home_tab_data.dart';
import 'package:sdtravelers/features/auth/controller/auth_controller.dart';
import 'package:sdtravelers/models/user_model.dart';
import 'package:sdtravelers/screens/tabs/home_tab_screen.dart';
import 'package:sdtravelers/screens/travel_product_search_screen.dart';
import 'package:sdtravelers/widgets/app_sidebar_drawer.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
    GetStorageService.resetTestMemory();
    Get.put<AuthController>(
      AuthController(
        initialUser: const AuthUser(
          phone: '+91 98765 43210',
          fullName: 'Aarav Kumar',
          email: 'aarav.kumar@email.com',
        ),
      ),
    );
  });

  tearDown(() {
    Get.reset();
    GetStorageService.resetTestMemory();
  });

  testWidgets('popular hotel cards open hotel search', (tester) async {
    RouteSettings? openedRoute;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeTabScreen(onSelectTab: (_) {})),
        onGenerateRoute: (settings) {
          openedRoute = settings;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(body: Text('Destination')),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hotels').first);
    await tester.pumpAndSettle();

    final hotelName = find.text(HomeTabData.stays.first.name).first;
    await tester.ensureVisible(hotelName);
    await tester.pump();
    await tester.tap(hotelName);
    await tester.pumpAndSettle();

    expect(openedRoute?.name, AppRoutes.travelProductSearch);
    expect(openedRoute?.arguments, TravelSearchProduct.hotels);
  });

  testWidgets(
    'popular destination preselects its destination in hotel search',
    (tester) async {
      tester.view.physicalSize = const Size(412, 892);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: HomeTabScreen(onSelectTab: (_) {})),
          onGenerateRoute: (settings) {
            final request = settings.arguments as TravelSearchRequest;
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => TravelProductSearchScreen(
                product: request.product,
                initialDestination: request.initialDestination,
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(
        find.byKey(const ValueKey('home-content-list')),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      final firstDestination = find.text(HomeTabData.destinations.first.title);
      await tester.ensureVisible(firstDestination);
      await tester.tap(firstDestination);
      await tester.pumpAndSettle();

      expect(find.text('Srinagar'), findsOneWidget);
    },
  );

  testWidgets('flight offer cards open flight search', (tester) async {
    RouteSettings? openedRoute;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeTabScreen(onSelectTab: (_) {})),
        onGenerateRoute: (settings) {
          openedRoute = settings;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const Scaffold(body: Text('Destination')),
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    final offerTitle = find.text(HomeTabData.websiteOffers.first.title).first;
    await tester.ensureVisible(offerTitle);
    await tester.pump();
    await tester.tap(offerTitle);
    await tester.pumpAndSettle();

    expect(openedRoute?.name, AppRoutes.flightSearch);
  });

  testWidgets('home vertical selection updates offers and discovery cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomeTabScreen(onSelectTab: (_) {})),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tour Packages').first);
    await tester.pumpAndSettle();
    expect(find.text('Handpicked tour packages'), findsOneWidget);
    expect(find.text(HomeTabData.websiteOffers.last.title), findsOneWidget);
    expect(find.text(HomeTabData.websiteOffers.first.title), findsNothing);

    await tester.tap(find.text('Buses').first);
    await tester.pumpAndSettle();
    expect(find.text('Popular coach routes'), findsOneWidget);
    expect(find.text(HomeTabData.websiteOffers[4].title), findsOneWidget);
    expect(find.text(HomeTabData.websiteOffers.last.title), findsNothing);
  });

  testWidgets('sidebar shortcuts return to the selected home tab', (
    tester,
  ) async {
    RouteSettings? openedRoute;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          drawer: const AppSidebarDrawer(),
          body: const Center(child: AppSidebarMenuButton()),
        ),
        onGenerateRoute: (settings) {
          openedRoute = settings;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => Text('Home tab ${settings.arguments}'),
          );
        },
      ),
    );
    await tester.tap(find.byType(AppSidebarMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(openedRoute?.name, AppRoutes.home);
    expect(openedRoute?.arguments, 4);
    expect(find.text('Home tab 4'), findsOneWidget);
  });
}
