import 'package:material_ui/material_ui.dart';

enum WebsiteVertical { flights, hotels, buses, tours }

class HomeServiceItem {
  const HomeServiceItem({
    required this.label,
    required this.icon,
    required this.destinationTab,
    this.opensFlightSearch = false,
  });

  final String label;
  final IconData icon;
  final int destinationTab;
  final bool opensFlightSearch;
}

class HomeIconItem {
  const HomeIconItem({required this.icon, required this.label, this.subtitle});

  final IconData icon;
  final String label;
  final String? subtitle;
}

class HomePhotoItem {
  const HomePhotoItem({
    required this.imagePath,
    required this.title,
    this.subtitle,
    this.badge,
    this.badgeIcon,
    this.price,
    this.tag,
    this.searchDestination,
  });

  final String imagePath;
  final String title;
  final String? subtitle;
  final String? badge;
  final IconData? badgeIcon;
  final String? price;
  final String? tag;
  final String? searchDestination;
}

class HomeStayItem {
  const HomeStayItem({
    required this.imagePath,
    required this.name,
    required this.location,
    required this.price,
    required this.rating,
    this.tag,
  });

  final String imagePath;
  final String name;
  final String location;
  final String price;
  final String rating;
  final String? tag;
}

class HomeOfferData {
  const HomeOfferData({
    required this.kicker,
    required this.title,
    required this.description,
    required this.discount,
    required this.couponCode,
  });

  final String kicker;
  final String title;
  final String description;
  final String discount;
  final String couponCode;
}

class HomePartnerOfferData {
  const HomePartnerOfferData({
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.imagePath,
    required this.imageSemanticLabel,
  });

  final String title;
  final String description;
  final String actionLabel;
  final String imagePath;
  final String imageSemanticLabel;
}

class WebsiteOfferItem {
  const WebsiteOfferItem({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.ctaLabel,
    required this.imagePath,
  });

  final String id;
  final String category; // Flights, Hotels, Buses, Holidays
  final String title;
  final String subtitle;
  final String code;
  final String ctaLabel;
  final String imagePath;
}

class WebsiteFareCorridor {
  const WebsiteFareCorridor({
    required this.routeLabel,
    required this.fromCode,
    required this.toCode,
    required this.priceLabel,
    this.badge,
  });

  final String routeLabel;
  final String fromCode;
  final String toCode;
  final String priceLabel;
  final String? badge;
}

class WebsiteReviewItem {
  const WebsiteReviewItem({
    required this.name,
    required this.tripLabel,
    required this.quote,
    required this.rating,
  });

  final String name;
  final String tripLabel;
  final String quote;
  final String rating;
}
