import 'package:get/get.dart';

import '../../configs/travel_search_config.dart';
import '../../data/travel_story_data.dart';
import '../../features/account/controller/account_controller.dart';
import '../../features/account/models/account_models.dart';
import '../../features/account/view/account_detail_screens.dart';
import '../../features/account/view/account_list_screens.dart';
import '../../features/account/view/customer_support_screen.dart';
import '../../features/account/view/travel_document_pdf_screen.dart';
import '../../features/account/view/wishlist_screen.dart';
import '../../features/auth/controller/auth_controller.dart';
import '../../features/auth/view/auth_screen.dart';
import '../../features/flights/controller/flight_booking_controller.dart';
import '../../features/flights/controller/flight_search_controller.dart';
import '../../features/flights/models/flight_models.dart';
import '../../features/flights/view/booking_confirmed_screen.dart';
import '../../features/flights/view/e_ticket_screen.dart';
import '../../features/flights/view/flight_addons_screen.dart';
import '../../features/flights/view/flight_book_review_screen.dart';
import '../../features/flights/view/flight_booking_review_screen.dart';
import '../../features/flights/view/flight_payment_processing_screen.dart';
import '../../features/flights/view/flight_payment_screen.dart';
import '../../features/flights/view/flight_results_screen.dart';
import '../../features/flights/view/flight_search_screen.dart';
import '../../features/flights/view/flight_travellers_screen.dart';
import '../../features/gift_cards/gift_cards_controller.dart';
import '../../features/gift_cards/gift_cards_screens.dart';
import '../../features/home/controller/home_controller.dart';
import '../../features/home/view/home_screen.dart';
import '../../features/home/view/search_screen.dart';
import '../../features/hotels/controller/hotel_search_controller.dart';
import '../../features/hotels/models/hotel_models.dart';
import '../../features/hotels/view/hotel_booking_screens.dart';
import '../../features/onboarding/controller/onboarding_controller.dart';
import '../../features/onboarding/controller/splash_controller.dart';
import '../../features/onboarding/view/onboarding_screen.dart';
import '../../features/onboarding/view/splash_screen.dart';
import '../../features/onboarding/view/welcome_screen.dart';
import '../../features/reviews/reviews_controller.dart';
import '../../features/reviews/reviews_screen.dart';
import '../../features/tours/controller/travel_product_search_controller.dart';
import '../../features/tours/models/tour_models.dart';
import '../../features/tours/view/tour_details_screen.dart';
import '../../features/tours/view/travel_product_search_results_screen.dart';
import '../../features/tours/view/travel_product_search_screen.dart';
import '../../features/travel_booking/controller/travel_booking_controller.dart';
import '../../features/travel_booking/view/travel_booking_flow_screen.dart';
import '../../features/travel_booking/view/travel_booking_review_screen.dart';
import '../../features/wallet/wallet_controller.dart';
import '../routes.dart';

/// Centralized GetX route bindings and pages registry.
/// Features are added here progressively as each module moves to GetX.
abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<void>(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.welcome,
      page: () => const WelcomeScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.auth,
      page: () => const AuthScreen(),
      binding: AuthBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.home,
      page: () => HomeScreen(
        initialTab: Get.arguments is int ? Get.arguments as int : 0,
      ),
      binding: HomeBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightSearch,
      page: () => const FlightSearchScreen(),
      binding: FlightSearchBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightResults,
      page: () {
        final args = Get.arguments;
        if (args is! FlightSearchCriteria) {
          throw ArgumentError.value(
            args,
            'arguments',
            'Flight results require FlightSearchCriteria.',
          );
        }
        return FlightResultsScreen(criteria: args);
      },
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightBook,
      page: () => const FlightBookReviewScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightTravellers,
      page: () => const FlightTravellersScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightAddOns,
      page: () => const FlightAddonsScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightReview,
      page: () => const FlightBookingReviewScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightPayment,
      page: () => const FlightPaymentScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.flightProcessing,
      page: () => const FlightPaymentProcessingScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingConfirmed,
      page: () => const BookingConfirmedScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.eticket,
      page: () => const ETicketScreen(),
      binding: FlightBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.hotelResults,
      page: () {
        final args = Get.arguments;
        if (args is! HotelSearchCriteria) {
          throw ArgumentError.value(
            args,
            'arguments',
            'Hotel results require HotelSearchCriteria.',
          );
        }
        return HotelResultsScreen(criteria: args);
      },
      binding: HotelSearchBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.hotelDetails,
      page: () {
        final args = Get.arguments;
        if (args is! HotelDetailsArguments) {
          throw ArgumentError.value(
            args,
            'arguments',
            'Hotel details require HotelDetailsArguments.',
          );
        }
        return HotelDetailsScreen(arguments: args);
      },
      binding: HotelSearchBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.travelProductSearch,
      page: () {
        final args = Get.arguments;
        final product = switch (args) {
          TravelSearchProduct product => product,
          TravelSearchRequest request => request.product,
          _ => null,
        };
        if (product == null) {
          throw ArgumentError.value(
            args,
            'arguments',
            'Travel search requires a TravelSearchProduct.',
          );
        }
        return TravelProductSearchScreen(
          product: product,
          initialDestination:
              args is TravelSearchRequest ? args.initialDestination : null,
        );
      },
      binding: TravelProductSearchBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.travelSearchResults,
      page: () {
        final args = Get.arguments;
        if (args is! TravelProductSearchCriteria) {
          throw ArgumentError.value(
            args,
            'arguments',
            'Travel product results require TravelProductSearchCriteria.',
          );
        }
        return TravelProductSearchResultsScreen(criteria: args);
      },
      binding: TravelProductSearchBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.travelStoryDetails,
      page: () {
        final storyId = Get.arguments;
        if (storyId is! String) {
          throw ArgumentError.value(
            storyId,
            'arguments',
            'Travel story details require a story ID.',
          );
        }
        final story = TravelStoryData.storyById(storyId);
        final tour = TravelStoryData.tourById(storyId);
        final details = TravelStoryData.detailsByStoryId(storyId);
        if (story == null || tour == null || details == null) {
          throw ArgumentError.value(
            storyId,
            'arguments',
            'No configured travel story exists for this ID.',
          );
        }
        return TourDetailsScreen(story: story, tour: tour, details: details);
      },
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.travelBookingReview,
      page: () {
        final draft = Get.arguments;
        if (draft is! TravelBookingDraft) {
          throw ArgumentError.value(
            draft,
            'arguments',
            'Booking review requires TravelBookingDraft.',
          );
        }
        return TravelBookingReviewScreen(draft: draft);
      },
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingSelection,
      page: () =>
          const TravelBookingFlowScreen(stage: TravelBookingStage.selection),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingTravellerDetails,
      page: () => const TravelBookingFlowScreen(
        stage: TravelBookingStage.travellerDetails,
      ),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingReview,
      page: () =>
          const TravelBookingFlowScreen(stage: TravelBookingStage.review),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingPayment,
      page: () =>
          const TravelBookingFlowScreen(stage: TravelBookingStage.payment),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingProcessing,
      page: () =>
          const TravelBookingFlowScreen(stage: TravelBookingStage.processing),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingPaymentPending,
      page: () => const TravelBookingFlowScreen(
        stage: TravelBookingStage.paymentPending,
      ),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.bookingConfirmation,
      page: () =>
          const TravelBookingFlowScreen(stage: TravelBookingStage.confirmation),
      binding: TravelBookingBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.search,
      page: () => SearchScreen(
        startWithVoice: Get.arguments == true,
        initialQuery: Get.arguments is String ? Get.arguments as String : '',
      ),
      binding: HomeBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.wishlist,
      page: () => const WishlistScreen(),
      binding: HomeBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountProfile,
      page: () => const EditProfileScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountRewards,
      page: () => const RewardsScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountWallet,
      page: () => const WalletScreen(),
      binding: WalletBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountTravellers,
      page: () => const SavedTravellersScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountDocuments,
      page: () => const TravelDocumentsScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountDocumentPreview,
      page: () {
        final document = Get.arguments;
        if (document is! TravelDocument) {
          throw ArgumentError.value(
            document,
            'arguments',
            'Travel document preview requires a TravelDocument.',
          );
        }
        return TravelDocumentPdfScreen(document: document);
      },
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountPriceAlerts,
      page: () => const PriceAlertsScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountPrivacy,
      page: () => const PrivacySecurityScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountPreferences,
      page: () => const LanguageCurrencyScreen(),
      binding: AccountBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountReviews,
      page: () => const MyReviewsScreen(),
      binding: ReviewsBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountGiftCards,
      page: () => const GiftCardsHomeScreen(),
      binding: GiftCardsBinding(),
    ),
    GetPage<void>(
      name: AppRoutes.accountSupport,
      page: () => const CustomerSupportScreen(),
    ),
  ];
}
