import 'package:material_ui/material_ui.dart';

enum TravelSearchProduct { hotels, buses, trains }

class TravelSearchRequest {
  const TravelSearchRequest({required this.product, this.initialDestination});

  final TravelSearchProduct product;
  final String? initialDestination;
}

extension TravelSearchProductDetails on TravelSearchProduct {
  String get label => switch (this) {
    TravelSearchProduct.hotels => 'Hotels',
    TravelSearchProduct.buses => 'Buses',
    TravelSearchProduct.trains => 'Trains',
  };

  String get pageTitle => switch (this) {
    TravelSearchProduct.hotels => 'HOTELS / STAYS',
    TravelSearchProduct.buses => 'BUSES / COACHES',
    TravelSearchProduct.trains => 'TRAINS / RAIL',
  };

  String get heading => switch (this) {
    TravelSearchProduct.hotels => 'Find your perfect stay',
    TravelSearchProduct.buses => 'Find your perfect ride',
    TravelSearchProduct.trains => 'Find your next rail journey',
  };

  String get description => switch (this) {
    TravelSearchProduct.hotels =>
      'Verified hotels, resorts, villas and homestays.',
    TravelSearchProduct.buses =>
      'Comfortable coaches with live tracking and safe journeys.',
    TravelSearchProduct.trains =>
      'Compare train services, journey times and travel classes.',
  };

  IconData get icon => switch (this) {
    TravelSearchProduct.hotels => Icons.apartment_rounded,
    TravelSearchProduct.buses => Icons.directions_bus_rounded,
    TravelSearchProduct.trains => Icons.train_rounded,
  };
}
