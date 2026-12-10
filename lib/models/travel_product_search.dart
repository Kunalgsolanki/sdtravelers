import 'travel_booking_draft.dart';

class TravelProductSearchCriteria {
  const TravelProductSearchCriteria({
    required this.kind,
    required this.travelDate,
    this.origin = '',
    this.destination = '',
    this.travelers = 1,
    this.travelClass = '',
  });

  final TravelBookingKind kind;
  final DateTime travelDate;
  final String origin;
  final String destination;
  final int travelers;
  final String travelClass;

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'travelDate': travelDate.toIso8601String(),
    'origin': origin,
    'destination': destination,
    'travelers': travelers,
    'travelClass': travelClass,
  };

  factory TravelProductSearchCriteria.fromJson(Map<String, dynamic> json) =>
      TravelProductSearchCriteria(
        kind: TravelBookingKind.values.firstWhere(
          (kind) => kind.name == json['kind'],
          orElse: () => throw FormatException(
            'Unknown travel product kind: ${json['kind']}',
          ),
        ),
        travelDate: DateTime.parse(json['travelDate'] as String),
        origin: json['origin'] as String? ?? '',
        destination: json['destination'] as String? ?? '',
        travelers: json['travelers'] as int? ?? 1,
        travelClass: json['travelClass'] as String? ?? '',
      );
}

class TravelSearchListing {
  const TravelSearchListing({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.price,
    required this.details,
  });

  final String id;
  final String title;
  final String subtitle;
  final String imageAsset;
  final int price;
  final Map<String, String> details;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'imageAsset': imageAsset,
    'price': price,
    'details': details,
  };

  factory TravelSearchListing.fromJson(Map<String, dynamic> json) {
    final details = json['details'] as Map<String, dynamic>? ?? const {};
    return TravelSearchListing(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      imageAsset: json['imageAsset'] as String? ?? '',
      price: json['price'] as int? ?? 0,
      details: details.map((key, value) => MapEntry(key, value.toString())),
    );
  }
}
