# SD Travelers — Flutter Architecture & Developer Guide

Welcome to **SD Travelers**. This guide explains how the project is organized using a beginner-friendly, feature-based **GetX** architecture modeled after the Omna Customer Flutter Project Guide.

---

## 1. Folder Structure

```text
lib/
  main.dart                    # App entry point (initializes GetStorage & EasyLocalization)
  app/
    app.dart                   # Root SdTravelersApp (GetMaterialApp, theme & localization)
    routes.dart                # Route name constants (AppRoutes) + fallback generator
    routes/
      app_pages.dart           # Centralized GetPage list & route-level Bindings
    theme/
      theme.dart               # Theme exports (AppColors, AppTheme, AppTypography, etc.)
  core/
    network/
      api_client.dart          # Cross-platform http client (HttpApiClient & ApiClient)
      api_endpoints.dart       # Centralized API URLs and endpoint builders
    services/
      storage_service.dart     # GetStorage persistence service (GetStorageService)
    utils/
      app_constants.dart       # Core constants exports
      app_helpers.dart         # Core utility helpers exports
  features/
    auth/                      # OTP sign-in, registration & user session
    onboarding/                # Splash screen, 3-step onboarding & welcome screen
    home/                      # Home shell, bottom tabs, parallax hero, offers & search
    flights/                   # Flight search, results, filters, checkout & e-ticket
    hotels/                    # Hotel results, filters, property details & room booking
    buses/                     # Coach listings, details & deck berth selection
    tours/                     # Tour itineraries & multi-vertical travel product search
    travel_booking/            # Shared checkout flow (hotels/buses/tours) & My Trips
    account/                   # Profile, saved travellers, travel docs, support, wishlist
    wallet/                    # Demo travel wallet & transaction history
    reviews/                   # Post-trip ratings and moderation list
    gift_cards/                # Create & redeem demo travel gift cards
      ├── controller/          # GetxController classes & Bindings
      ├── models/              # Feature data models & enums
      ├── repository/          # Mock / API / GetStorage repositories
      ├── view/                # Screen widgets (StatelessWidget / StatefulWidget + Obx)
      └── widgets/             # Widgets used only by this feature
  shared/
    constants/                 # App-wide UI constants & asset paths
    helpers/                   # Date & INR currency formatting helpers (FormatHelpers)
    widgets/                   # Reusable widgets shared across multiple features
```

---

## 2. Purpose of Each Layer

| Layer | Responsibility | Rule of Thumb |
| :--- | :--- | :--- |
| **`app/`** | Wires the entire app together: routes, bindings, themes, and root `GetMaterialApp`. | No business logic or API calls here. |
| **`core/`** | Shared infrastructure (`http` client, API endpoints, `GetStorageService`, global utils). | Feature-agnostic building blocks only. |
| **`features/<name>/view/`** | UI layouts and user interaction handlers. | Keep widgets visual; delegate decisions to the controller. |
| **`features/<name>/controller/`** | Reactive `.obs` state, input validation, and business rules (`GetxController`). | Calls repositories; never builds widgets or uses `BuildContext` for state. |
| **`features/<name>/repository/`** | Talks to HTTP APIs (`ApiClient`) or local storage (`GetStorageService`). | Only layer that parses JSON or calls network/storage APIs. |
| **`features/<name>/models/`** | Plain immutable Dart classes (`fromJson`, `toJson`, `copyWith`). | Zero Flutter UI or GetX imports. |
| **`features/<name>/widgets/`** | UI components specific to one feature (e.g., `WebsiteHeroSliverAppBar`). | Move here first; promote to `shared/widgets/` if 2+ features use it. |
| **`shared/`** | Common buttons, headers, cards, scroll parallax widgets, and `intl` formatters. | Reusable across any feature. |

---

## 3. GetX State Management Basics

Instead of boilerplate `ChangeNotifier` / `Provider` trees, SD Travelers uses **GetX**:

1. **Controller (`GetxController`)** holds reactive variables using `.obs`:
   ```dart
   class FlightSearchController extends GetxController {
     final RxBool nonStopOnly = false.obs;
     final Rx<FlightTripType> tripType = FlightTripType.oneWay.obs;

     void setNonStopOnly(bool value) {
       nonStopOnly.value = value; // Automatically notifies listening Obx widgets
     }
   }
   ```
2. **Reactive UI (`Obx`)** rebuilds *only* the wrapped widget whenever an `.obs` variable read inside it changes:
   ```dart
   Obx(() => Checkbox(
     value: controller.nonStopOnly.value,
     onChanged: (v) => controller.setNonStopOnly(v ?? false),
   ))
   ```
   > **Important:** Every `Obx(() => ...)` block must read at least one `.obs` value during build. Avoid wrapping a giant static layout in `Obx`—wrap only the dynamic part.

3. **Dependency Injection (`Bindings`, `Get.lazyPut`, `Get.find`)**:
   - `Get.lazyPut<T>(() => ...)` registers a factory so the controller is created only when first needed.
   - `Get.find<T>()` retrieves the active controller instance without needing `BuildContext` or passing parameters manually across 5 widgets.

---

## 4. Controller Lifecycle

GetX manages creation and cleanup automatically when a route opens and closes:

- **`onInit()`**: Runs once when the controller is allocated (use for initial data loading like `loadSavedBookings()`, creating `TextEditingController`s or `PageController`s).
- **`onReady()`**: Runs one frame after the screen renders (safe for showing initial snackbars/dialogs).
- **`onClose()`**: Runs automatically when the route pops and GetX removes the controller from memory (dispose `TextEditingController`s, timers, or scroll controllers here).

Example from `OnboardingGetxController`:

```dart
@override
void onInit() {
  super.onInit();
  pageController = PageController(initialPage: currentIndex.value);
}

@override
void onClose() {
  pageController.dispose();
  super.onClose();
}
```

---

## 5. Navigation and Route Bindings

All route strings live in `lib/app/routes.dart` (`AppRoutes`), and GetX route-to-binding mappings live in `lib/app/routes/app_pages.dart` (`AppPages.pages`):

```dart
GetPage<void>(
  name: AppRoutes.hotelResults,
  page: () => HotelResultsScreen(criteria: Get.arguments as HotelSearchCriteria),
  binding: HotelSearchBinding(),
),
```

Why route-level `Bindings` matter:
- Controllers stay **route-scoped** instead of keeping every screen alive globally in RAM.
- Only truly app-wide dependencies (`GetStorageService`, `ApiClient`, `AccountController`) are kept `permanent: true` inside `SdTravelersApp` (`lib/app/app.dart`).

Navigating cleanly with GetX:
```dart
// Navigate to a named route with arguments
Navigator.of(context).pushNamed(AppRoutes.hotelResults, arguments: criteria);
// or with GetX:
Get.toNamed<void>(AppRoutes.hotelResults, arguments: criteria);
```

---

## 6. API Integration (`http` + `ApiClient`)

API configuration and requests are centralized in `lib/core/network/`:

- **`lib/core/network/api_endpoints.dart`**: Defines `ApiEndpoints.baseUrl`, `/flights/search`, `/hotels/search`, and `/travel-products/<kind>/search`.
- **`lib/core/network/api_client.dart`**: Wraps `package:http` (`HttpApiClient`) with consistent JSON headers, response status validation, `HttpApiException` errors, and connection cleanup.

Example in a repository (`lib/features/hotels/repository/hotel_repository.dart`):

```dart
class ApiHotelRepository implements HotelRepository {
  const ApiHotelRepository({required this.client});

  final ApiClient client;

  @override
  Future<List<Hotel>> searchHotels(HotelSearchCriteria criteria) async {
    final response = await client.post(
      ApiEndpoints.hotelSearch,
      body: criteria.toJson(),
    );
    final payload = response is Map<String, dynamic>
        ? response['results']
        : response;
    if (payload is! List) {
      throw const FormatException('Hotel search response must be a list.');
    }
    return payload
        .map((item) => Hotel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
```

---

## 7. Local Persistence (`GetStorageService`)

Key-value persistence uses `get_storage` via `lib/core/services/storage_service.dart` (`GetStorageService implements LocalStorageService`).

- Initialized once at startup in `lib/main.dart` via `await GetStorageService.init();`.
- Features store structured lists/objects as JSON strings through repositories such as:
  - `LocalFlightBookingRepository` (`sd_travelers_bookings`)
  - `LocalBookingRepository` (`sd_travelers_shared_bookings`)
  - `LocalAccountRepository` (`sd_saved_travellers`, `sd_travel_documents`, `sd_account_preferences`)
  - `LocalAuthRepository` (`sd_current_user`, `sd_registered_users`)

---

## 8. How to Add a New Feature (Step-by-Step)

Suppose you want to add a **Cab Booking** feature:

1. **Create the feature folders**:
   ```text
   lib/features/cabs/
     models/
     repository/
     controller/
     view/
     widgets/
   ```
2. **Add the model** (`models/cab_model.dart`):
   Create an immutable Dart class with `fromJson` / `toJson`.
3. **Add the repository** (`repository/cab_repository.dart`):
   Define an abstract interface `CabRepository` plus `ApiCabRepository` (using `ApiClient`) or `MockCabRepository`.
4. **Create the controller and binding** (`controller/cab_controller.dart`):
   ```dart
   class CabController extends GetxController {
     CabController({required CabRepository repository}) : _repository = repository;
     final CabRepository _repository;

     final RxList<CabOffer> cabs = <CabOffer>[].obs;
     final RxBool isLoading = false.obs;

     Future<void> search(String city) async {
       isLoading.value = true;
       try {
         cabs.assignAll(await _repository.search(city));
       } finally {
         isLoading.value = false;
       }
     }
   }

   class CabBinding extends Bindings {
     @override
     void dependencies() {
       Get.lazyPut<CabRepository>(() => const MockCabRepository());
       Get.lazyPut<CabController>(() => CabController(repository: Get.find()));
     }
   }
   ```
5. **Create the view** (`view/cab_search_screen.dart`):
   Access the controller with `Get.find<CabController>()` and wrap reactive portions in `Obx(() => ...)`.
6. **Register the route**:
   Add `static const cabSearch = '/cabs';` in `AppRoutes` (`lib/app/routes.dart`) and register `GetPage(name: AppRoutes.cabSearch, page: () => const CabSearchScreen(), binding: CabBinding())` in `lib/app/routes/app_pages.dart`.

---

## 9. Running Quality Checks

Always run static analysis and tests after making changes:

```bash
flutter analyze --no-pub
flutter test --no-pub
```
