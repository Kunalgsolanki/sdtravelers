# SD Travelers

SD Travelers is a modular Flutter travel application for discovering and
booking flights, hotels, buses, trains, holiday packages, and travel services.
The app follows an MVC-style presentation structure with Provider state
management, reusable widgets, centralized routes, mock repositories, and
device-local storage.

## Features

- Phone-based authentication and guest access
- Onboarding, welcome, splash, and localized app experience
- Flight search, flight results, traveller details, add-ons, review, payment,
  confirmation, and e-ticket screens
- Hotel search, hotel results, property details, and hotel booking flow
- Bus search, coach selection, 3D-style seat selection, booking details, and
  coach information
- Train and package/travel product search and booking flows
- My Trips and saved booking information
- Wishlist management
- Explore, offers, profile, rewards, wallet, and account sections
- Saved travellers and travel document/PDF management
- Language and currency preferences
- Privacy and security settings
- Full customer support screen with FAQ search, support channels, service
  categories, active trip help, and support ticket forms
- Responsive Material 3 UI using centralized colors, gradients, spacing,
  typography, and radius tokens

## Supported screens

### Entry and authentication

| Screen | File | Description |
|---|---|---|
| Splash | `screens/splash_screen.dart` | App startup and initial routing |
| Onboarding | `screens/onboarding_screen.dart` | First-run feature introduction |
| Welcome | `screens/welcome_screen.dart` | Welcome and sign-in entry |
| Authentication | `screens/auth_screen.dart` | Sign-in or registration |

### Main navigation

| Tab | File | Description |
|---|---|---|
| Home | `screens/tabs/home_tab_screen.dart` | Travel search and featured services |
| Explore | `screens/tabs/explore_tab_screen.dart` | Destinations and travel discovery |
| My Trips | `screens/tabs/my_trips_tab_screen.dart` | Current and previous trips |
| Offers | `screens/tabs/offers_tab_screen.dart` | Discounts and promotional offers |
| Account | `screens/tabs/account_tab_screen.dart` | Profile and account settings |

### Booking and search

| Screen | File |
|---|---|
| General Search | `screens/search_screen.dart` |
| Flight Search | `screens/flight_search_screen.dart` |
| Flight Results | `screens/flight_results_screen.dart` |
| Flight Booking Review | `screens/flight_book_review_screen.dart` |
| Flight Travellers | `screens/flight_travellers_screen.dart` |
| Flight Add-ons | `screens/flight_addons_screen.dart` |
| Flight Review | `screens/flight_booking_review_screen.dart` |
| Flight Payment | `screens/flight_payment_screen.dart` |
| Payment Processing | `screens/flight_payment_processing_screen.dart` |
| Booking Confirmed | `screens/booking_confirmed_screen.dart` |
| E-Ticket | `screens/e_ticket_screen.dart` |
| Hotel Booking Screens | `screens/hotel_booking_screens.dart` |
| Travel Product Search | `screens/travel_product_search_screen.dart` |
| Travel Product Results | `screens/travel_product_search_results_screen.dart` |
| Travel Booking Flow | `screens/travel_booking_flow_screen.dart` |
| Travel Booking Review | `screens/travel_booking_review_screen.dart` |
| Bus Search | `screens/bus/bus_search_results_screen.dart` |
| Bus Seat Selection | `screens/bus/bus_seat_selection_screen.dart` |
| Bus Coach Details | `screens/bus/bus_coach_details_screen.dart` |

### Account and support

| Screen | File | Function |
|---|---|---|
| Wishlist | `screens/wishlist_screen.dart` | Saved travel items |
| Profile | `screens/account/account_detail_screens.dart` | Edit profile, rewards, wallet, privacy, and preferences |
| Saved Travellers | `screens/account/account_list_screens.dart` | Manage traveller records |
| Travel Documents | `screens/account/account_list_screens.dart` | Store travel document details and PDFs |
| Document Preview | `screens/account/travel_document_pdf_screen.dart` | Preview a stored travel PDF |
| Customer Support | `screens/customer_support_screen.dart` | Help search, FAQ, contacts, and ticket form |

## Project structure

```text
lib/
├── app/
│   ├── app.dart                 # Application providers and localization setup
│   └── routes.dart              # Centralized route names and route builder
├── configs/
│   └── travel_search_config.dart
├── controllers/
│   └── onboarding and splash controllers
├── data/
│   └── Mock catalog and discovery data
├── models/
│   └── Account, booking, flight, hotel, travel, and user models
├── providers/
│   └── ChangeNotifier application state
├── repositories/
│   └── Auth, discovery, flight, hotel, and booking repositories
├── screens/
│   ├── account/                 # Account and document screens
│   ├── bus/                     # Bus search, coach, and seat screens
│   ├── tabs/                    # Bottom-navigation tab screens
│   └── *_screen.dart            # Standalone and booking screens
├── services/
│   └── API, storage, session, asset, PDF, and booking services
├── theme/
│   ├── app_colors.dart
│   ├── app_gradients.dart
│   ├── app_radius.dart
│   ├── app_spacing.dart
│   ├── app_theme.dart
│   └── app_typography.dart
├── utils/
│   └── Constants and helper utilities
├── widgets/
│   ├── booking/
│   ├── bus/
│   ├── flights/
│   ├── home/
│   ├── support/
│   └── travel_search/
└── main.dart
```

## Architecture

The application uses a practical MVC-style structure:

- **Models** represent typed application data and JSON conversion.
- **Views** are screens and reusable widgets.
- **Controllers and providers** coordinate state and business operations.
- **Repositories** provide a data boundary and currently use mock implementations.
- **Services** handle storage, sessions, API access, assets, and travel PDFs.
- **Centralized routes** keep navigation in `lib/app/routes.dart`.
- **Provider** manages application state without introducing a heavier framework.

Screens are kept separate from API and data-access logic. Repeated UI elements
are extracted into widgets such as the sidebar, support components, booking
cards, flight cards, bus seat components, and travel forms.

## Design system

The interface uses the SD Travelers brand palette and shared design tokens:

- Ocean blue, sky blue, deep navy, and warm orange accents
- Rounded 8, 12, 16, and 24 px surfaces
- A 4/8/12/16/24 px spacing scale
- Plus Jakarta Sans typography
- Material 3 controls and navigation
- Centralized theme and responsive layout behavior

## Requirements

- Flutter SDK compatible with Dart `^3.14.0`
- Android device/emulator or another configured Flutter target
- Internet access only for network-dependent features; mock app flows work
  locally

## Getting started

```powershell
cd "<project-directory>"
flutter pub get
flutter run
```

Useful validation commands:

```powershell
dart format lib
flutter analyze
flutter test
```

## Configuration

- Mock repositories are registered in `lib/app/app.dart`.
- SharedPreferences-backed storage is used for local profile, preference,
  booking, traveller, and document state.
- Travel PDFs are handled with platform-specific storage implementations.
- Easy Localization loads locale resources from `assets/translations/`.
- Image assets are loaded from `assets/images/`.

## Navigation routes

Main routes include:

- `/` — Splash
- `/onboarding` — Onboarding
- `/welcome` — Welcome
- `/auth` — Authentication
- `/home` — Main tab interface
- `/search` — General search
- `/flights` — Flight search
- `/flight-results` — Flight results
- `/hotels/results` and `/hotels/details` — Hotel flow
- `/travel-search` — Bus/train/package search
- `/wishlist` — Wishlist
- `/account/support` — Customer Support
- `/booking/...` — Travel booking flow
- `/flights/...` — Flight booking flow
- `/my-trips/eticket` — E-ticket

## Current integration status

The project uses mock discovery and booking repositories for app flows. Live
API integration can be added behind the existing API client and repository
interfaces. Customer support actions are currently UI-level demonstrations;
WhatsApp, telephone, refund, and ticket-backend integrations require platform
and backend configuration.
