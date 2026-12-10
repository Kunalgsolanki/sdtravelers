import 'package:material_ui/material_ui.dart';

import '../models/home_tab_item.dart';
import '../utils/constants.dart';

/// Centralized home discovery & promotional data aligned with `sd-travels-pied.vercel.app`.
class HomeTabData {
  const HomeTabData._();

  static const services = <HomeServiceItem>[
    HomeServiceItem(
      label: 'Flights',
      icon: Icons.flight_takeoff_rounded,
      destinationTab: 0,
      opensFlightSearch: true,
    ),
    HomeServiceItem(
      label: 'Hotels',
      icon: Icons.apartment_rounded,
      destinationTab: 1,
    ),
    HomeServiceItem(
      label: 'Buses',
      icon: Icons.directions_bus_rounded,
      destinationTab: 1,
    ),
    HomeServiceItem(
      label: 'Tours',
      icon: Icons.explore_rounded,
      destinationTab: 1,
    ),
  ];

  static const quickFlightCorridors = <WebsiteFareCorridor>[
    WebsiteFareCorridor(
      routeLabel: 'Delhi ⇄ Mumbai',
      fromCode: 'DEL',
      toCode: 'BOM',
      priceLabel: 'From ₹4,150',
    ),
    WebsiteFareCorridor(
      routeLabel: 'Bengaluru ⇄ Delhi',
      fromCode: 'BLR',
      toCode: 'DEL',
      priceLabel: 'From ₹4,650',
    ),
    WebsiteFareCorridor(
      routeLabel: 'Ahmedabad ⇄ Goa',
      fromCode: 'AMD',
      toCode: 'GOI',
      priceLabel: 'From ₹4,350',
    ),
    WebsiteFareCorridor(
      routeLabel: 'Mumbai ⇄ Dubai',
      fromCode: 'BOM',
      toCode: 'DXB',
      priceLabel: 'Intl Deal',
      badge: 'Intl',
    ),
    WebsiteFareCorridor(
      routeLabel: 'Delhi ⇄ Srinagar',
      fromCode: 'DEL',
      toCode: 'SXR',
      priceLabel: 'Scenic',
      badge: 'Scenic',
    ),
  ];

  static const websiteOffers = <WebsiteOfferItem>[
    WebsiteOfferItem(
      id: 'off-flt-1',
      category: 'Flights',
      title: 'Up to 20% OFF* on Non-Stop Flights',
      subtitle:
          'Instant savings with SDFLY500 on IndiGo, Air India & Akasa Air.',
      code: 'SDFLY500',
      ctaLabel: 'BOOK NOW',
      imagePath: AppConstants.photoFlightWing,
    ),
    WebsiteOfferItem(
      id: 'off-flt-2',
      category: 'Flights',
      title: 'Fly to Dubai & Colombo from ₹11,800',
      subtitle: 'Special Flexi fares with complimentary check-in baggage.',
      code: 'SDINTL',
      ctaLabel: 'EXPLORE',
      imagePath: AppConstants.photoDubaiSkyline,
    ),
    WebsiteOfferItem(
      id: 'off-htl-1',
      category: 'Hotels',
      title: 'Save Big and Travel Smart: Up to 35% OFF*',
      subtitle:
          'On curated Taj, Welcomhotel & Ginger beach stays in Goa & Udaipur.',
      code: 'SDSTAY35',
      ctaLabel: 'BOOK NOW',
      imagePath: AppConstants.photoResortPool,
    ),
    WebsiteOfferItem(
      id: 'off-htl-2',
      category: 'Hotels',
      title: 'Free Breakfast + 24h Free Cancellation',
      subtitle: 'Lock luxury palace & villa stays at zero upfront stress.',
      code: 'SDFLEX',
      ctaLabel: 'VIEW STAYS',
      imagePath: AppConstants.photoLuxuryVilla,
    ),
    WebsiteOfferItem(
      id: 'off-bus-1',
      category: 'Buses',
      title: 'Flat 15% OFF on SD Royal Volvo Sleepers',
      subtitle:
          'Overnight coaches across Gujarat, Rajasthan, Goa & Maharashtra.',
      code: 'SDBUS15',
      ctaLabel: 'BOOK SEAT',
      imagePath: AppConstants.photoTravelMountain,
    ),
    WebsiteOfferItem(
      id: 'off-tour-1',
      category: 'Holidays',
      title: 'Kashmir & Kerala Houseboat Early Bird Deals',
      subtitle: 'Handcrafted 5–6 night itineraries starting from ₹24,500.',
      code: 'SDESCAPE',
      ctaLabel: 'EXPLORE',
      imagePath: AppConstants.photoKashmirValley,
    ),
  ];

  static const airlineStores = <HomePhotoItem>[
    HomePhotoItem(
      title: 'Air India Express',
      subtitle: 'Fly direct across 30+ Indian hubs & Gulf routes',
      imagePath: AppConstants.photoFlightWing,
      badge: 'Zero Convenience Fee',
    ),
    HomePhotoItem(
      title: 'IndiGo 6E Prime',
      subtitle: 'India\'s most punctual fleet · Fast-forward check-in',
      imagePath: AppConstants.photoBeachHero,
      badge: 'Most Booked',
    ),
    HomePhotoItem(
      title: 'Air India & Vistara',
      subtitle: 'Complimentary hot meals & spacious cabin comfort',
      imagePath: AppConstants.photoDubaiSkyline,
      badge: 'Full Service',
    ),
  ];

  static const busOperators = <HomePhotoItem>[
    HomePhotoItem(
      title: 'SD Travelers Royal Coach',
      subtitle: 'Verified Ladies Seats · Live GPS · Blankets & Lounge',
      imagePath: AppConstants.photoTravelMountain,
      badge: '4.9★ Rated',
      price: 'From ₹899',
    ),
    HomePhotoItem(
      title: 'Zingbus Maxx Luxury',
      subtitle: '2+1 AC Sleeper · On-time guarantee',
      imagePath: AppConstants.photoHimalayaNepal,
      badge: 'Zero Cancel Fee',
      price: 'From ₹1,049',
    ),
    HomePhotoItem(
      title: 'VRL Travels Prime',
      subtitle: 'Overnight coastal & intercity sleeper coaches',
      imagePath: AppConstants.photoBeachHero,
      badge: 'Live Tracking',
      price: 'From ₹950',
    ),
  ];

  static const hotelBrands = <HomePhotoItem>[
    HomePhotoItem(
      title: 'Taj Cidade & Candolim',
      subtitle: 'Goa · 5★ Beachfront',
      imagePath: AppConstants.photoResortPool,
      price: '₹9,800/nt',
    ),
    HomePhotoItem(
      title: 'Trident Lake Pichola',
      subtitle: 'Udaipur · Heritage Palace',
      imagePath: AppConstants.photoLuxuryVilla,
      price: '₹8,400/nt',
    ),
    HomePhotoItem(
      title: 'Welcomhotel Marine Drive',
      subtitle: 'Mumbai · Sea-Facing',
      imagePath: AppConstants.photoDubaiSkyline,
      price: '₹7,600/nt',
    ),
    HomePhotoItem(
      title: 'Tree of Life Aravalli',
      subtitle: 'Jaipur · Garden Villas',
      imagePath: AppConstants.photoBaliTemple,
      price: '₹6,900/nt',
    ),
  ];

  static const hostingBanners = <HomePhotoItem>[
    HomePhotoItem(
      imagePath: AppConstants.photoBeachHero,
      title: 'Signature Escapes. Handpicked for you.',
      subtitle: '4-star & 5-star stays with private chauffeur  →',
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoKashmirValley,
      title: 'Paradise Kashmir Alpine Escape',
      subtitle: 'Srinagar, Gulmarg & Pahalgam · 5 Nights  →',
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoKeralaBackwaters,
      title: 'Kerala Backwaters & Munnar Mist',
      subtitle: 'Private Alleppey Houseboat Cruise  →',
    ),
  ];

  static const destinations = <HomePhotoItem>[
    HomePhotoItem(
      imagePath: AppConstants.photoKashmirValley,
      title: 'Paradise Kashmir Alpine Escape',
      subtitle: '5N / 6D · Srinagar · Gulmarg · Pahalgam',
      badge: 'Most Popular',
      price: '₹24,500',
      searchDestination: 'Srinagar',
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoKeralaBackwaters,
      title: 'Kerala Backwaters & Munnar Mist',
      subtitle: '4N / 5D · Kochi · Munnar · Alleppey',
      badge: 'Weekend Hit',
      price: '₹24,500',
      searchDestination: 'Alleppey',
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoBaliTemple,
      title: 'Bali — Ubud & Nusa Penida',
      subtitle: '5N / 6D · Jungle Villa · Beach Clubs',
      badge: 'Island Gateway',
      price: '₹48,900',
      searchDestination: 'Ubud, Bali',
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoSriLankaTrain,
      title: 'Amazing Sri Lanka',
      subtitle: '6N / 7D · Kandy · Ella Train · Bentota',
      badge: 'International',
      price: '₹55,800',
      searchDestination: 'Kandy, Sri Lanka',
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoVietnamBay,
      title: 'Vietnam Icons — Hanoi to Da Nang',
      subtitle: '6N / 7D · Ha Long Bay · Golden Bridge',
      badge: 'International',
      price: '₹51,900',
      searchDestination: 'Hanoi, Vietnam',
    ),
  ];

  static const stories = <HomePhotoItem>[
    HomePhotoItem(
      imagePath: AppConstants.photoSriLankaTrain,
      title: 'Scenic Nine Arch & Ella',
      subtitle: 'Sri Lanka Rail & Coast',
      badgeIcon: Icons.play_arrow_rounded,
    ),
    HomePhotoItem(
      imagePath: AppConstants.photoHimalayaNepal,
      title: 'Himalayan Sunrise Trails',
      subtitle: 'Curated Mountain Escapes',
      badgeIcon: Icons.play_arrow_rounded,
    ),
  ];

  static const stays = <HomeStayItem>[
    HomeStayItem(
      imagePath: AppConstants.photoResortPool,
      name: 'Taj Cidade & Candolim Retreat',
      location: 'Goa',
      price: '₹9,800',
      rating: '4.9/5',
      tag: '5★ Beachfront',
    ),
    HomeStayItem(
      imagePath: AppConstants.photoLuxuryVilla,
      name: 'Trident & Lake Pichola Heritage',
      location: 'Udaipur',
      price: '₹8,400',
      rating: '4.8/5',
      tag: 'Heritage Palace',
    ),
    HomeStayItem(
      imagePath: AppConstants.photoDubaiSkyline,
      name: 'Welcomhotel Marine Drive & Spa',
      location: 'Mumbai',
      price: '₹7,600',
      rating: '4.7/5',
      tag: 'Sea-Facing',
    ),
    HomeStayItem(
      imagePath: AppConstants.photoBaliTemple,
      name: 'The Alpine Chalet & Hosteller',
      location: 'Manali',
      price: '₹3,950',
      rating: '4.6/5',
      tag: 'Mountain View',
    ),
  ];

  static const welcomeOffer = HomeOfferData(
    kicker: 'TRAVEL KA FESTIVAL SALE',
    title: 'UP TO 25% OFF* on Flights & Stays',
    description: 'Instant savings with SDFLY500 on IndiGo, Air India, Akasa Air & Taj resorts.',
    discount: 'Up to ₹755 OFF',
    couponCode: 'SDFLY500',
  );

  static const partnerOffers = <HomePartnerOfferData>[
    HomePartnerOfferData(
      title: 'Safe Drive Royal Coach',
      description:
          'Verified Ladies Seats, Live GPS tracking & zero cancellation fees.',
      actionLabel: 'Book seat',
      imagePath: AppConstants.photoTravelMountain,
      imageSemanticLabel: 'Luxury sleeper coach scenic highway',
    ),
    HomePartnerOfferData(
      title: 'Private Chauffeur Tours',
      description: 'Save ₹6,000 per person on Sri Lanka, Bali & Vietnam handcrafted packages.',
      actionLabel: 'View packages',
      imagePath: AppConstants.photoBaliTemple,
      imageSemanticLabel: 'Bali temple & resort tour package',
    ),
  ];

  static const trustItems = <HomeIconItem>[
    HomeIconItem(
      icon: Icons.verified_user_rounded,
      label: 'Safe Drive Promise',
      subtitle: 'Zero hidden fees & 24×7 concierge',
    ),
    HomeIconItem(
      icon: Icons.bolt_rounded,
      label: 'Instant E-Tickets',
      subtitle: 'OTP sync & instant boarding pass',
    ),
    HomeIconItem(
      icon: Icons.account_balance_wallet_rounded,
      label: '4 Verticals, 1 Wallet',
      subtitle: 'Flights, Hotels, Buses & Tours',
    ),
  ];

  static const quickBenefits = <HomeIconItem>[
    HomeIconItem(icon: Icons.flight_takeoff_rounded, label: 'Zero Fee'),
    HomeIconItem(icon: Icons.shield_outlined, label: 'Price Drop'),
    HomeIconItem(icon: Icons.event_seat_rounded, label: 'Ladies Seat'),
    HomeIconItem(icon: Icons.support_agent_rounded, label: '24×7 Care'),
  ];

  static const discoverMore = <HomeIconItem>[
    HomeIconItem(icon: Icons.flight_rounded, label: 'Flights'),
    HomeIconItem(icon: Icons.hotel_rounded, label: 'Hotels'),
    HomeIconItem(icon: Icons.directions_bus_rounded, label: 'Buses'),
    HomeIconItem(icon: Icons.explore_rounded, label: 'Tours'),
  ];

  static const reviews = <WebsiteReviewItem>[
    WebsiteReviewItem(
      name: 'Aarav Mehta',
      tripLabel: 'Mumbai → Dubai · Flight + Hotel',
      quote: 'Booked IndiGo non-stop and our Goa resort in under 2 minutes. Instant e-boarding pass and SDFLY500 worked right away!',
      rating: '5.0',
    ),
    WebsiteReviewItem(
      name: 'Priya Nair',
      tripLabel: 'Ahmedabad → Udaipur · Royal Coach',
      quote: 'Loved the Verified Ladies Seat indicator and live GPS coach tracking. Cleanest overnight Volvo sleeper experience.',
      rating: '4.9',
    ),
    WebsiteReviewItem(
      name: 'Rohan & Sneha',
      tripLabel: '6N Kashmir Alpine Escape',
      quote: 'From Srinagar Shikara ride to Gulmarg gondola & private cab, Safe Drive Travels handled every detail effortlessly.',
      rating: '5.0',
    ),
  ];
}
