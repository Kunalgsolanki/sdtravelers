import 'package:material_ui/material_ui.dart';

import '../screens/home_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/search_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/welcome_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/flight_results_screen.dart';
import '../screens/flight_search_screen.dart';
import '../screens/travel_product_search_screen.dart';
import '../screens/hotel_booking_screens.dart';
import '../screens/travel_booking_review_screen.dart';
import '../screens/travel_booking_flow_screen.dart';
import '../screens/travel_product_search_results_screen.dart';
import '../screens/tour_details_screen.dart';
import '../data/travel_story_data.dart';
import '../screens/flight_book_review_screen.dart';
import '../screens/flight_travellers_screen.dart';
import '../screens/flight_addons_screen.dart';
import '../screens/flight_booking_review_screen.dart';
import '../screens/flight_payment_screen.dart';
import '../screens/flight_payment_processing_screen.dart';
import '../screens/booking_confirmed_screen.dart';
import '../screens/e_ticket_screen.dart';
import '../screens/account/account_detail_screens.dart';
import '../screens/account/account_list_screens.dart';
import '../screens/account/travel_document_pdf_screen.dart';
import '../screens/customer_support_screen.dart';
import '../configs/travel_search_config.dart';
import '../models/flight_search_models.dart';
import '../models/account_models.dart';
import '../models/hotel_models.dart';
import '../models/travel_booking_draft.dart';
import '../models/travel_product_search.dart';
import '../features/reviews/reviews_screen.dart';
import '../features/gift_cards/gift_cards_screens.dart';

/// Centralized route names and builder for SD Travelers navigation.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String auth = '/auth';
  static const String home = '/home';
  static const String search = '/search';
  static const String flightSearch = '/flights';
  static const String travelProductSearch = '/travel-search';
  static const String hotelResults = '/hotels/results';
  static const String hotelDetails = '/hotels/details';
  static const String travelBookingReview = '/booking/review';
  static const String travelStoryDetails = '/travel-stories/details';
  static const String travelSearchResults = '/travel-search/results';
  static const String flightResults = '/flight-results';
  static const String wishlist = '/wishlist';
  static const String accountProfile = '/account/profile';
  static const String accountRewards = '/account/rewards';
  static const String accountWallet = '/account/wallet';
  static const String accountTravellers = '/account/travellers';
  static const String accountDocuments = '/account/documents';
  static const String accountDocumentPreview = '/account/documents/preview';
  static const String accountPriceAlerts = '/account/price-alerts';
  static const String accountPrivacy = '/account/privacy';
  static const String accountPreferences = '/account/preferences';
  static const String accountSupport = '/account/support';
  static const String accountReviews = '/account/reviews';
  static const String accountGiftCards = '/account/gift-cards';

  // Booking flow routes
  static const String flightBook = '/flights/book';
  static const String flightTravellers = '/flights/travellers';
  static const String flightAddOns = '/flights/addons';
  static const String flightReview = '/flights/review';
  static const String flightPayment = '/flights/payment';
  static const String flightProcessing = '/flights/processing';
  static const String bookingConfirmed = '/booking-confirmed';
  static const String bookingSelection = '/booking/selection';
  static const String bookingTravellerDetails = '/booking/travellers';
  static const String bookingReview = '/booking/review-details';
  static const String bookingPayment = '/booking/payment';
  static const String bookingProcessing = '/booking/processing';
  static const String bookingPaymentPending = '/booking/payment-pending';
  static const String bookingConfirmation = '/booking/confirmation';
  static const String eticket = '/my-trips/eticket';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case onboarding:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case welcome:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WelcomeScreen(),
        );
      case auth:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthScreen(),
        );
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => HomeScreen(
            initialTab: settings.arguments is int
                ? settings.arguments! as int
                : 0,
          ),
        );
      case search:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SearchScreen(
            startWithVoice: settings.arguments == true,
            initialQuery: settings.arguments is String
                ? settings.arguments! as String
                : '',
          ),
        );
      case flightSearch:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightSearchScreen(),
        );
      case travelProductSearch:
        final arguments = settings.arguments;
        final product = switch (arguments) {
          TravelSearchProduct product => product,
          TravelSearchRequest request => request.product,
          _ => null,
        };
        if (product == null) {
          throw ArgumentError.value(
            arguments,
            'settings.arguments',
            'Travel search requires a TravelSearchProduct.',
          );
        }
        final initialDestination = arguments is TravelSearchRequest
            ? arguments.initialDestination
            : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TravelProductSearchScreen(
            product: product,
            initialDestination: initialDestination,
          ),
        );
      case travelSearchResults:
        final criteria = settings.arguments;
        if (criteria is! TravelProductSearchCriteria) {
          throw ArgumentError.value(
            criteria,
            'settings.arguments',
            'Travel product results require TravelProductSearchCriteria.',
          );
        }
        if (criteria.kind != TravelBookingKind.bus &&
            criteria.kind != TravelBookingKind.train) {
          throw ArgumentError.value(
            criteria.kind,
            'settings.arguments.kind',
            'Travel product results support buses and trains.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TravelProductSearchResultsScreen(criteria: criteria),
        );
      case travelStoryDetails:
        final storyId = settings.arguments;
        if (storyId is! String) {
          throw ArgumentError.value(
            storyId,
            'settings.arguments',
            'Travel story details require a story ID.',
          );
        }
        final story = TravelStoryData.storyById(storyId);
        final tour = TravelStoryData.tourById(storyId);
        final details = TravelStoryData.detailsByStoryId(storyId);
        if (story == null || tour == null || details == null) {
          throw ArgumentError.value(
            storyId,
            'settings.arguments',
            'No configured travel story exists for this ID.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              TourDetailsScreen(story: story, tour: tour, details: details),
        );
      case hotelResults:
        final criteria = settings.arguments;
        if (criteria is! HotelSearchCriteria) {
          throw ArgumentError.value(
            criteria,
            'settings.arguments',
            'Hotel results require HotelSearchCriteria.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => HotelResultsScreen(criteria: criteria),
        );
      case hotelDetails:
        final arguments = settings.arguments;
        if (arguments is! HotelDetailsArguments) {
          throw ArgumentError.value(
            arguments,
            'settings.arguments',
            'Hotel details require HotelDetailsArguments.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => HotelDetailsScreen(arguments: arguments),
        );
      case travelBookingReview:
        final draft = settings.arguments;
        if (draft is! TravelBookingDraft) {
          throw ArgumentError.value(
            draft,
            'settings.arguments',
            'Booking review requires TravelBookingDraft.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TravelBookingReviewScreen(draft: draft),
        );
      case bookingSelection:
        return _bookingFlowRoute(settings, TravelBookingStage.selection);
      case bookingTravellerDetails:
        return _bookingFlowRoute(settings, TravelBookingStage.travellerDetails);
      case bookingReview:
        return _bookingFlowRoute(settings, TravelBookingStage.review);
      case bookingPayment:
        return _bookingFlowRoute(settings, TravelBookingStage.payment);
      case bookingProcessing:
        return _bookingFlowRoute(settings, TravelBookingStage.processing);
      case bookingPaymentPending:
        return _bookingFlowRoute(settings, TravelBookingStage.paymentPending);
      case bookingConfirmation:
        return _bookingFlowRoute(settings, TravelBookingStage.confirmation);
      case flightResults:
        return _flightResultsRoute(settings);
      case wishlist:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WishlistScreen(),
        );
      case accountProfile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const EditProfileScreen(),
        );
      case accountRewards:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RewardsScreen(),
        );
      case accountWallet:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WalletScreen(),
        );
      case accountTravellers:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SavedTravellersScreen(),
        );
      case accountDocuments:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const TravelDocumentsScreen(),
        );
      case accountDocumentPreview:
        final document = settings.arguments;
        if (document is! TravelDocument) {
          throw ArgumentError.value(
            document,
            'settings.arguments',
            'Travel document preview requires a TravelDocument.',
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => TravelDocumentPdfScreen(document: document),
        );
      case accountPriceAlerts:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PriceAlertsScreen(),
        );
      case accountPrivacy:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PrivacySecurityScreen(),
        );
      case accountPreferences:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LanguageCurrencyScreen(),
        );
      case accountReviews:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MyReviewsScreen(),
        );
      case accountGiftCards:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const GiftCardsHomeScreen(),
        );
      case accountSupport:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CustomerSupportScreen(),
        );

      // ── Booking flow ──────────────────────────────────────────────────────
      case flightBook:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightBookReviewScreen(),
        );
      case flightTravellers:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightTravellersScreen(),
        );
      case flightAddOns:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightAddonsScreen(),
        );
      case flightReview:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightBookingReviewScreen(),
        );
      case flightPayment:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightPaymentScreen(),
        );
      case flightProcessing:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const FlightPaymentProcessingScreen(),
        );
      case bookingConfirmed:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const BookingConfirmedScreen(),
        );
      case eticket:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ETicketScreen(),
        );

      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
    }
  }

  static Route<void> _flightResultsRoute(RouteSettings settings) {
    final arguments = settings.arguments;
    if (arguments is! FlightSearchCriteria) {
      throw ArgumentError.value(
        arguments,
        'settings.arguments',
        'Flight results require FlightSearchCriteria.',
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => FlightResultsScreen(criteria: arguments),
    );
  }

  static Route<void> _bookingFlowRoute(
    RouteSettings settings,
    TravelBookingStage stage,
  ) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => TravelBookingFlowScreen(stage: stage),
    );
  }
}
