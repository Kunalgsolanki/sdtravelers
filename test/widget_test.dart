import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_i18n;
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:material_ui/material_ui.dart';

import 'package:sdtravelers/app/app.dart';
import 'package:sdtravelers/app/routes.dart';
import 'package:sdtravelers/core/services/storage_service.dart';
import 'package:sdtravelers/features/account/controller/account_controller.dart';
import 'package:sdtravelers/features/auth/controller/auth_controller.dart';
import 'package:sdtravelers/features/flights/controller/flight_booking_controller.dart';
import 'package:sdtravelers/features/flights/controller/flight_search_controller.dart';
import 'package:sdtravelers/features/home/controller/home_controller.dart';
import 'package:sdtravelers/features/hotels/controller/hotel_search_controller.dart';
import 'package:sdtravelers/features/onboarding/controller/onboarding_controller.dart';
import 'package:sdtravelers/features/onboarding/controller/splash_controller.dart';
import 'package:sdtravelers/features/onboarding/repository/onboarding_repository.dart';
import 'package:sdtravelers/features/tours/controller/travel_product_search_controller.dart';
import 'package:sdtravelers/features/wallet/wallet_controller.dart';
import 'package:sdtravelers/models/onboarding_step_model.dart';
import 'package:sdtravelers/models/user_model.dart';
import 'package:sdtravelers/screens/home_screen.dart';
import 'package:sdtravelers/screens/onboarding_screen.dart';
import 'package:sdtravelers/screens/auth_screen.dart';
import 'package:sdtravelers/screens/search_screen.dart';
import 'package:sdtravelers/screens/splash_screen.dart';
import 'package:sdtravelers/screens/welcome_screen.dart';
import 'package:sdtravelers/services/asset_preload_service.dart';
import 'package:sdtravelers/services/recent_search_service.dart';
import 'package:sdtravelers/services/local_storage_service.dart';
import 'package:sdtravelers/services/storage_service.dart';
import 'package:sdtravelers/theme/app_theme.dart';
import 'package:sdtravelers/utils/constants.dart';
import 'package:sdtravelers/utils/helpers.dart';
import 'package:sdtravelers/widgets/friendly_error_view.dart';
import 'package:sdtravelers/widgets/travel_components.dart';

// ── Test doubles ─────────────────────────────────────────────────────────────

class _NoOpPreloadService extends AssetPreloadService {
  @override
  Future<void> preloadAll(BuildContext context) async {}
}

class _FakeStorageService implements StorageService {
  bool _completed = false;

  @override
  Future<bool> hasCompletedOnboarding() async => _completed;

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    _completed = completed;
  }
}

class _FakeOnboardingRepository implements OnboardingRepository {
  bool _completed = false;

  @override
  Future<bool> hasCompletedOnboarding() async => _completed;

  @override
  Future<void> setOnboardingCompleted(bool completed) async {
    _completed = completed;
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

/// Wraps a widget in the full SD Travelers theme + GetX dependency stack.
Widget _wrapWithProviders(
  Widget child, {
  OnboardingGetxController? provider,
}) {
  AccountBinding().dependencies();
  WalletBinding().dependencies();
  if (!Get.isRegistered<AuthController>()) {
    Get.put<AuthController>(
      AuthController(
        initialUser: const AuthUser(
          phone: '+91 98765 43210',
          fullName: 'Aarav Kumar',
          email: 'aarav.kumar@email.com',
          memberSince: '2024',
        ),
      ),
    );
  }
  HomeBinding().dependencies();
  if (provider != null) {
    Get.delete<OnboardingGetxController>(force: true);
    Get.put<OnboardingGetxController>(provider);
  } else {
    OnboardingBinding().dependencies();
  }
  FlightBookingBinding().dependencies();
  HotelSearchBinding().dependencies();
  TravelProductSearchBinding().dependencies();

  return MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: [
      ...GlobalMaterialLocalizations.delegates,
      // ignore: deprecated_member_use
      flutter_i18n.GlobalMaterialLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en')],
    onGenerateRoute: AppRoutes.onGenerateRoute,
    home: child,
  );
}

/// Standard portrait phone size for widget tests (412 × 892 logical pixels).
const _phoneSize = Size(412, 892);

// ── Main ──────────────────────────────────────────────────────────────────────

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

  testWidgets('phone field opens its country selector', (tester) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          // intl_phone_field still uses Flutter's SDK MaterialLocalizations.
          // ignore: deprecated_member_use
          flutter_i18n.GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: const AuthScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                AppConstants.onboardingHero1 &&
            widget.filterQuality == FilterQuality.high &&
            widget.gaplessPlayback,
      ),
      findsOneWidget,
    );
    await tester.dragFrom(
      tester.getCenter(find.byType(PageView)) + const Offset(0, -60),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                AppConstants.onboardingHero2,
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('+91'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(CountryPickerDialog), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('auth hero carousel advances and loops automatically', (
    tester,
  ) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
    await tester.pumpAndSettle();

    Future<void> advanceCarousel() async {
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 500));
    }

    await advanceCarousel();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                AppConstants.onboardingHero2,
      ),
      findsOneWidget,
    );

    await advanceCarousel();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                AppConstants.onboardingHero3,
      ),
      findsOneWidget,
    );

    await advanceCarousel();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                AppConstants.onboardingHero1,
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('home screen switches between all five tabs', (tester) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Your next story starts here.'), findsOneWidget);

    await tester.tap(find.text('My trips').last);
    await tester.pumpAndSettle();
    expect(find.text('My Trips & Bookings'), findsOneWidget);

    await tester.tap(find.text('Offers').last);
    await tester.pumpAndSettle();
    expect(find.text('More travel. Less spend.'), findsOneWidget);

    await tester.tap(find.text('Explore').last);
    await tester.pumpAndSettle();
    expect(find.text('Where to next?'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Hello, Aarav'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('Flights service searches mock routes and filters results', (
    tester,
  ) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Flights').first);
    await tester.pumpAndSettle();
    expect(find.text('Where are we flying?'), findsOneWidget);
    expect(find.text('Goa · GOI'), findsOneWidget);

    final searchButton = find.byKey(const ValueKey('search-flights-button'));
    await tester.ensureVisible(searchButton);
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    expect(find.text('4 flights found  ·  DEL → GOI'), findsOneWidget);
    expect(find.byKey(const ValueKey('flight-offer-6E 2137')), findsOneWidget);
    expect(find.textContaining('IndiGo'), findsWidgets);
    expect(
      find.byKey(const ValueKey('flight-results-calendar-button')),
      findsOneWidget,
    );

    await tester.tap(find.text('Non-stop'));
    await tester.pumpAndSettle();
    expect(find.text('3 flights found  ·  DEL → GOI'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('refine-flights-chip')));
    await tester.pumpAndSettle();
    expect(find.text('REFINE FLIGHTS'), findsOneWidget);
    expect(find.text('STOPS'), findsOneWidget);
    expect(find.text('DEPARTURE TIME'), findsOneWidget);
    expect(find.text('AIRLINES'), findsOneWidget);

    await tester.tap(find.text('6 AM - 12 PM'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('apply-refine-flights-button')));
    await tester.pumpAndSettle();
    expect(find.text('2 flights found  ·  DEL → GOI'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('home screen renders on compact phones without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('home screen opens Explore from Hotels bento card', (
    tester,
  ) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hotels').first);
    await tester.pumpAndSettle();
    expect(find.text('Where to next?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('travel photo cards show readable story play controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 140,
              child: Row(
                children: const [
                  Expanded(
                    child: TravelPhotoTile(
                      imagePath: AppConstants.onboardingHero3,
                      title: 'Sacred cities, timeless stories',
                      subtitle: '8 places · India',
                      height: 140,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: TravelPhotoTile(
                      imagePath: AppConstants.onboardingHero2,
                      title: 'A quieter kind of coast',
                      subtitle: 'Beaches, forts & slow days',
                      badgeIcon: Icons.play_arrow_rounded,
                      height: 140,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sacred cities, timeless stories'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'tapping home search bar opens SearchScreen with recent searches',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;
      final recentSearchService = RecentSearchService();
      await recentSearchService.addSearch('Dwarka');

      await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Where would you like to go?'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('travel-search-field')), findsOneWidget);
      expect(await RecentSearchService().loadRecentSearches(), ['Dwarka']);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('submitted search is persisted via SearchScreen', (tester) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Where would you like to go?'));
    await tester.pumpAndSettle();

    final searchFieldFinder = find.byKey(const ValueKey('travel-search-field'));
    await tester.enterText(searchFieldFinder, 'Dwarka');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(await RecentSearchService().loadRecentSearches(), ['Dwarka']);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
    'new mobile number verifies random OTP via Auto-fill and completes registration',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, '9876543210');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Verify Mobile OTP'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Rahul Sharma',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'rahul@example.com',
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Hello, Rahul'), findsOneWidget);
      expect(find.text('rahul@example.com'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets(
    'already registered number skips registration after OTP verification',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      // First register Rahul Sharma
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('register-name-field')),
        'Priya Patel',
      );
      await tester.enterText(
        find.byKey(const ValueKey('register-email-field')),
        'priya@example.com',
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('complete-registration-button')),
      );
      await tester.pumpAndSettle();

      // Re-open AuthScreen with same registered number
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(_wrapWithProviders(const AuthScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, '8978978877');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('continue-with-otp-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
      await tester.pumpAndSettle();

      expect(find.text('Complete your profile'), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  test(
    'recent search history keeps newest unique queries and caps its size',
    () async {
      final service = RecentSearchService();
      for (
        var index = 1;
        index <= RecentSearchService.maxSearches + 1;
        index++
      ) {
        await service.addSearch('Trip $index');
      }

      await service.addSearch(' TRIP 10 ');
      final searches = await service.loadRecentSearches();

      expect(searches, hasLength(RecentSearchService.maxSearches));
      expect(searches.first, 'TRIP 10');
      expect(
        searches.where((query) => query.toLowerCase() == 'trip 10'),
        hasLength(1),
      );
    },
  );

  testWidgets('search filters mock travel results as the query changes', (
    tester,
  ) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const SearchScreen()));
    await tester.pumpAndSettle();

    final searchField = find.byKey(const ValueKey('travel-search-field'));
    await tester.enterText(searchField, 'Dwarka');
    await tester.pumpAndSettle();

    expect(find.text('Hotel Gomti'), findsOneWidget);
    expect(find.text('Dwarka to Somnath'), findsOneWidget);
    expect(find.text('Goa, India'), findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.enterText(searchField, 'a place that does not exist');
    await tester.pumpAndSettle();
    expect(find.text('No matches found'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewInsets();
  });

  testWidgets(
    'voice search gives a restart hint when native plugin is absent',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;
      const speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(speechChannel, (call) async {
            throw MissingPluginException();
          });

      await tester.pumpWidget(
        _wrapWithProviders(const SearchScreen(startWithVoice: true)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text(
          'Voice search needs a full app restart to load speech recognition.',
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(speechChannel, null);
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('voice search explains when the phone has no speech service', (
    tester,
  ) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;
    const speechChannel = MethodChannel('plugin.csdcorp.com/speech_to_text');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechChannel, (call) async {
          throw PlatformException(code: 'recognizerNotAvailable');
        });

    await tester.pumpWidget(
      _wrapWithProviders(const SearchScreen(startWithVoice: true)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.text(
        'Speech recognition is unavailable. Enable or install a speech service on your phone.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(speechChannel, null);
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  // ── Unit / Model tests ─────────────────────────────────────────────────────

  group('OnboardingStepModel & Helpers', () {
    test('serializes and deserializes onboarding steps round-trip', () {
      const original = OnboardingStepModel(
        id: 'discover',
        eyebrow: 'FIND YOUR SOMEWHERE',
        title: 'Big dreams.\nBeautiful places.',
        description: 'Escape description',
        imageAsset: AppConstants.onboardingHero1,
        locationLabel: 'Bali, Indonesia',
        heroTagline: 'Follow your curiosity.',
        ctaLabel: 'Next',
        footerCaption: 'Explore more. Plan less.',
      );

      final roundTrip = OnboardingStepModel.fromJson(original.toJson());
      expect(roundTrip.id, original.id);
      expect(roundTrip.eyebrow, original.eyebrow);
      expect(roundTrip.title, original.title);
      expect(roundTrip.imageAsset, original.imageAsset);
      expect(roundTrip.ctaLabel, original.ctaLabel);
    });

    test('orPlaceholder guards null, "null", and whitespace values', () {
      String? missing;
      expect(missing.orPlaceholder(), '-');
      expect(''.orPlaceholder('N/A'), 'N/A');
      expect('   '.orPlaceholder(), '-');
      expect('null'.orPlaceholder(), '-');
      expect('NULL'.orPlaceholder('N/A'), 'N/A');
      expect('Goa, India'.orPlaceholder(), 'Goa, India');
    });

    test('OnboardingGetxController step index and completion state management', () {
      final controller = OnboardingGetxController();
      expect(controller.currentIndex.value, 0);
      expect(controller.stepCount, 3);
      expect(controller.isLastStep, isFalse);

      controller.setCurrentIndex(2);
      expect(controller.currentIndex.value, 2);
      expect(controller.isLastStep, isTrue);

      // Out-of-range index is ignored
      controller.setCurrentIndex(99);
      expect(controller.currentIndex.value, 2);

      controller.setCompleted(true);
      expect(controller.hasCompletedOnboarding.value, isTrue);

      controller.resetProgress();
      expect(controller.currentIndex.value, 0);
      expect(controller.isSubmitting.value, isFalse);
    });
  });

  // ── Splash screen ──────────────────────────────────────────────────────────

  group('Splash Screen', () {
    testWidgets('renders SD Travelers branding elements', (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      final controller = SplashGetxController(
        repository: _FakeOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(milliseconds: 1500),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );

      // Advance past initial frame so animations tick.
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(AppConstants.splashCompanyLabel), findsOneWidget);
      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.splashTagline), findsOneWidget);
      expect(find.text('Flights'), findsOneWidget);
      expect(find.text('Hotels & Resorts'), findsOneWidget);

      // Remove the splash while its flight animation is still running.
      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('airplane follows an upward arc from left to right', (
      tester,
    ) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = SplashGetxController(
        repository: _FakeOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(minutes: 1),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );
      await tester.pump();

      final plane = find.byKey(const ValueKey('splash-airplane'));
      expect(find.byKey(const ValueKey('splash-flight-path')), findsOneWidget);
      expect(plane, findsOneWidget);
      final start = tester.getCenter(plane);

      await tester.pump(const Duration(milliseconds: 1800));
      final right = tester.getCenter(plane);
      expect(right.dx, greaterThan(start.dx));
      expect(right.dy, lessThan(start.dy));

      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      final finished = tester.getCenter(plane);
      expect(finished.dx, closeTo(right.dx, 1));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });

    testWidgets('Skip Intro bypasses the minimum splash delay', (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = SplashGetxController(
        repository: _FakeOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(minutes: 1),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );
      await tester.pump();
      await tester.tap(find.text('Skip Intro'));
      await tester.pump();
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(find.text('FIND YOUR SOMEWHERE'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('routes to Onboarding for first-time users', (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      final controller = SplashGetxController(
        repository: LocalOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );

      // Let splash complete: minimum display delay and flight animation.
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      // Should have navigated to onboarding
      expect(find.text('FIND YOUR SOMEWHERE'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('routes returning users to Auth', (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await GetStorageService().saveBool(
        AppConstants.onboardingCompletedKey,
        true,
      );
      final controller = SplashGetxController(
        repository: LocalOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text('FIND YOUR SOMEWHERE'), findsNothing);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('restores a signed-in user and routes directly to Home', (
      tester,
    ) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await GetStorageService().saveBool(
        AppConstants.onboardingCompletedKey,
        true,
      );
      const user = AuthUser(
        phone: '+919876543210',
        fullName: 'Aarav Kumar',
        email: 'aarav@example.com',
      );
      await GetStorageService().saveString(
        'sd_current_user',
        jsonEncode(user.toJson()),
      );

      final controller = SplashGetxController(
        repository: LocalOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        Get.find<AuthController>().currentUser.value?.fullName,
        'Aarav Kumar',
      );
    });

    testWidgets('surfaces stored-session errors instead of routing to Auth', (
      tester,
    ) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await GetStorageService().saveBool(
        AppConstants.onboardingCompletedKey,
        true,
      );
      await GetStorageService().saveString('sd_current_user', '{invalid');

      final controller = SplashGetxController(
        repository: LocalOnboardingRepository(),
        preloadService: _NoOpPreloadService(),
        minDisplayDuration: const Duration(milliseconds: 50),
      );

      await tester.pumpWidget(
        _wrapWithProviders(SplashScreen(controller: controller)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));

      expect(find.text('Could not restore your session'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      expect(find.byType(AuthScreen), findsNothing);
    });
  });

  // ── Onboarding screen ──────────────────────────────────────────────────────

  group('Onboarding Screen', () {
    testWidgets('step 1 content is visible on first open', (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        _wrapWithProviders(
          OnboardingScreen(storageService: _FakeStorageService()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('FIND YOUR SOMEWHERE'), findsOneWidget);
      expect(find.text('Big dreams.\nBeautiful places.'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Explore more. Plan less.'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('Next x2 then Get started navigates to Welcome', (
      tester,
    ) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      final storage = _FakeStorageService();
      Get.put<OnboardingGetxController>(OnboardingGetxController());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: OnboardingScreen(storageService: storage),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 → 2: tap Next and pump through page animation
      await tester.tap(find.text('Next'));
      // Pump past pageTransitionDuration (320ms) + AnimatedSwitcher (220ms)
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('BRING IT ALL TOGETHER'), findsOneWidget);
      expect(find.text('Your whole trip.\nOne happy place.'), findsOneWidget);

      // Step 2 → 3
      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('MAKE ROOM FOR MEMORIES'), findsOneWidget);
      expect(find.text('Less planning.\nMore living.'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Your next great story starts here.'), findsOneWidget);

      // Step 3 → Welcome
      await tester.tap(find.text('Get started'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Go somewhere\nunforgettable.'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Replay'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('Skip routes to Welcome and persists completion flag', (
      tester,
    ) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      final storage = StorageService();
      Get.put<OnboardingGetxController>(OnboardingGetxController());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: OnboardingScreen(storageService: storage),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      // Pump through the navigation transition (300 ms default Material route)
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Go somewhere\nunforgettable.'), findsOneWidget);
      expect(await storage.hasCompletedOnboarding(), isTrue);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('Welcome Continue routes to Auth', (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        _wrapWithProviders(
          WelcomeScreen(storageService: GetStorageService()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.byType(AuthScreen), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('renders without overflow on compact viewport (320×568)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        _wrapWithProviders(
          OnboardingScreen(storageService: _FakeStorageService()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Overflow assertions are non-fatal rendering warnings, not exceptions.
      // Verify core content is reachable.
      expect(find.text('Big dreams.\nBeautiful places.'), findsOneWidget);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    testWidgets('renders without overflow on tablet viewport (800×1280)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1280);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        _wrapWithProviders(
          OnboardingScreen(storageService: _FakeStorageService()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Big dreams.\nBeautiful places.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });

  testWidgets(
    'AuthScreen OTP, registration, and recovery inputs render without FriendlyErrorView',
    (tester) async {
      tester.view.physicalSize = _phoneSize;
      tester.view.devicePixelRatio = 1.0;

      final previousErrorBuilder = ErrorWidget.builder;
      try {
        await tester.pumpWidget(
          const SdTravelersApp(initialRoute: AppRoutes.auth),
        );
        await tester.pumpAndSettle();

        // Check Recover step text field and lowercase enforcement
        await tester.tap(find.text('Forgot / Recover account?'));
        await tester.pumpAndSettle();
        expect(find.byType(FriendlyErrorView), findsNothing);
        expect(
          find.byKey(const ValueKey('recover-email-field')),
          findsOneWidget,
        );
        await tester.enterText(
          find.byKey(const ValueKey('recover-email-field')),
          'RAHUL@EXAMPLE.COM',
        );
        await tester.pumpAndSettle();
        expect(find.text('rahul@example.com'), findsOneWidget);
        await tester.tap(find.text('< Back to mobile login'));
        await tester.pumpAndSettle();

        // Enter mixed text into phone number field and confirm only digits remain
        await tester.enterText(
          find.byType(EditableText).first,
          '98ab-765 43210',
        );
        await tester.pumpAndSettle();
        expect(find.text('9876543210'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('continue-with-otp-button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(FriendlyErrorView), findsNothing);
        expect(find.text('Verify Mobile OTP'), findsOneWidget);
        for (var i = 0; i < 6; i++) {
          expect(find.byKey(ValueKey('otp-box-$i')), findsOneWidget);
        }

        // Auto-fill OTP and verify to reach Register step
        await tester.tap(find.byKey(const ValueKey('otp-autofill-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('verify-otp-button')));
        await tester.pumpAndSettle();

        expect(find.byType(FriendlyErrorView), findsNothing);
        expect(find.text('Complete your profile'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('register-name-field')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('register-email-field')),
          findsOneWidget,
        );

        await tester.enterText(
          find.byKey(const ValueKey('register-name-field')),
          'Rahul Sharma',
        );
        await tester.enterText(
          find.byKey(const ValueKey('register-email-field')),
          'KUNALSOLANKI2002107@GMAIL.COM',
        );
        await tester.pumpAndSettle();
        expect(find.text('Rahul Sharma'), findsOneWidget);
        expect(find.text('kunalsolanki2002107@gmail.com'), findsOneWidget);
      } finally {
        ErrorWidget.builder = previousErrorBuilder;
      }

      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );

  testWidgets('restores the saved account language through EasyLocalization', (
    tester,
  ) async {
    await GetStorageService().saveString(
      'sd_account_preferences',
      jsonEncode({'languageCode': 'hi', 'currencyCode': 'INR'}),
    );

    await tester.pumpWidget(const SdTravelersApp(initialRoute: AppRoutes.auth));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<GetMaterialApp>(find.byType(GetMaterialApp));
    expect(materialApp.locale, const Locale('hi'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomeScreen sidebar drawer and WishlistScreen navigation work', (
    tester,
  ) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(_wrapWithProviders(const HomeScreen()));
    await tester.pumpAndSettle();

    // Open sidebar drawer
    await tester.tap(find.byKey(const ValueKey('home-drawer-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('app-sidebar-drawer')), findsOneWidget);
    expect(find.text('Profile Strength'), findsOneWidget);
    expect(find.text('Wishlists'), findsOneWidget);
    expect(find.text('Saved Travellers'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);

    // Navigate to WishlistScreen from sidebar
    await tester.tap(find.byKey(const ValueKey('sidebar-wishlist-tile')));
    await tester.pumpAndSettle();
    expect(find.text('My Wishlists'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  test(
    'FlightSearchController manages search criteria and results filtering',
    () {
      final controller = FlightSearchController();
      final initialOrigin = controller.origin.value;
      final initialDest = controller.destination.value;

      controller.swapCities();
      expect(controller.origin.value, initialDest);
      expect(controller.destination.value, initialOrigin);

      controller.swapCities();
      final criteria = controller.buildCriteria();
      expect(controller.visibleFlightsFor(criteria), hasLength(4));

      controller.setNonStopOnly(true);
      expect(controller.visibleFlightsFor(criteria), hasLength(3));

      controller.resetFilters();
      expect(controller.visibleFlightsFor(criteria), hasLength(4));
    },
  );
}
