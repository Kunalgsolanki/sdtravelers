enum FlightTripType { oneWay, roundTrip, multiCity }

enum FlightCabinClass { economy, premiumEconomy, business, first }

enum FlightFareType { regular, student, senior, armedForces, doctorNurse }

extension FlightTripTypeLabel on FlightTripType {
  String get label => switch (this) {
    FlightTripType.oneWay => 'One way',
    FlightTripType.roundTrip => 'Round trip',
    FlightTripType.multiCity => 'Multi-city',
  };
}

extension FlightCabinClassLabel on FlightCabinClass {
  String get label => switch (this) {
    FlightCabinClass.economy => 'Economy',
    FlightCabinClass.premiumEconomy => 'Premium economy',
    FlightCabinClass.business => 'Business',
    FlightCabinClass.first => 'First',
  };
}

extension FlightFareTypeLabel on FlightFareType {
  String get label => switch (this) {
    FlightFareType.regular => 'Regular',
    FlightFareType.student => 'Student',
    FlightFareType.senior => 'Senior citizen',
    FlightFareType.armedForces => 'Armed forces',
    FlightFareType.doctorNurse => 'Doctor & nurse',
  };
}

class FlightCity {
  const FlightCity({
    required this.name,
    required this.code,
    required this.airport,
    required this.state,
  });

  final String name;
  final String code;
  final String airport;
  final String state;

  String get label => '$name · $code';

  Map<String, dynamic> toJson() => {
    'name': name,
    'code': code,
    'airport': airport,
    'state': state,
  };

  factory FlightCity.fromJson(Map<String, dynamic> json) => FlightCity(
    name: json['name'] as String? ?? '',
    code: json['code'] as String? ?? '',
    airport: json['airport'] as String? ?? '',
    state: json['state'] as String? ?? '',
  );
}

class FlightSegmentSearch {
  const FlightSegmentSearch({
    required this.origin,
    required this.destination,
    required this.departureDate,
  });

  final FlightCity origin;
  final FlightCity destination;
  final DateTime departureDate;

  Map<String, dynamic> toJson() => {
    'origin': origin.toJson(),
    'destination': destination.toJson(),
    'departureDate': departureDate.toIso8601String(),
  };

  factory FlightSegmentSearch.fromJson(Map<String, dynamic> json) =>
      FlightSegmentSearch(
        origin: FlightCity.fromJson(json['origin'] as Map<String, dynamic>),
        destination: FlightCity.fromJson(
          json['destination'] as Map<String, dynamic>,
        ),
        departureDate: DateTime.parse(json['departureDate'] as String),
      );
}

class FlightSearchCriteria {
  const FlightSearchCriteria({
    required this.tripType,
    required this.segments,
    required this.passengers,
    required this.cabinClass,
    required this.fareType,
    this.returnDate,
    this.gstDetails = false,
    this.flexibleDates = true,
    this.priceProtection = false,
  });

  final FlightTripType tripType;
  final List<FlightSegmentSearch> segments;
  final DateTime? returnDate;
  final int passengers;
  final FlightCabinClass cabinClass;
  final FlightFareType fareType;
  final bool gstDetails;
  final bool flexibleDates;
  final bool priceProtection;

  FlightSegmentSearch get firstSegment => segments.first;

  Map<String, dynamic> toJson() => {
    'tripType': tripType.name,
    'segments': segments.map((segment) => segment.toJson()).toList(),
    'returnDate': returnDate?.toIso8601String(),
    'passengers': passengers,
    'cabinClass': cabinClass.name,
    'fareType': fareType.name,
    'gstDetails': gstDetails,
    'flexibleDates': flexibleDates,
    'priceProtection': priceProtection,
  };

  factory FlightSearchCriteria.fromJson(Map<String, dynamic> json) {
    T enumValue<T extends Enum>(List<T> values, Object? value) {
      return values.firstWhere(
        (option) => option.name == value,
        orElse: () => throw FormatException('Unknown enum value: $value'),
      );
    }

    final rawSegments = json['segments'] as List<dynamic>? ?? const [];
    return FlightSearchCriteria(
      tripType: enumValue(FlightTripType.values, json['tripType']),
      segments: rawSegments
          .map(
            (segment) =>
                FlightSegmentSearch.fromJson(segment as Map<String, dynamic>),
          )
          .toList(),
      returnDate: json['returnDate'] == null
          ? null
          : DateTime.parse(json['returnDate'] as String),
      passengers: json['passengers'] as int? ?? 1,
      cabinClass: enumValue(FlightCabinClass.values, json['cabinClass']),
      fareType: enumValue(FlightFareType.values, json['fareType']),
      gstDetails: json['gstDetails'] as bool? ?? false,
      flexibleDates: json['flexibleDates'] as bool? ?? true,
      priceProtection: json['priceProtection'] as bool? ?? false,
    );
  }
}

class FlightOffer {
  const FlightOffer({
    required this.originCode,
    required this.destinationCode,
    required this.airline,
    required this.flightNumber,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.stops,
    required this.stopLabel,
    required this.price,
    this.seatsLeft,
    this.offerLabel,
  });

  final String originCode;
  final String destinationCode;
  final String airline;
  final String flightNumber;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int stops;
  final String stopLabel;
  final int price;
  final int? seatsLeft;
  final String? offerLabel;

  Map<String, dynamic> toJson() => {
    'originCode': originCode,
    'destinationCode': destinationCode,
    'airline': airline,
    'flightNumber': flightNumber,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'duration': duration,
    'stops': stops,
    'stopLabel': stopLabel,
    'price': price,
    'seatsLeft': seatsLeft,
    'offerLabel': offerLabel,
  };

  factory FlightOffer.fromJson(Map<String, dynamic> json) => FlightOffer(
    originCode: json['originCode'] as String? ?? '',
    destinationCode: json['destinationCode'] as String? ?? '',
    airline: json['airline'] as String? ?? '',
    flightNumber: json['flightNumber'] as String? ?? '',
    departureTime: json['departureTime'] as String? ?? '',
    arrivalTime: json['arrivalTime'] as String? ?? '',
    duration: json['duration'] as String? ?? '',
    stops: json['stops'] as int? ?? 0,
    stopLabel: json['stopLabel'] as String? ?? '',
    price: json['price'] as int? ?? 0,
    seatsLeft: json['seatsLeft'] as int?,
    offerLabel: json['offerLabel'] as String?,
  );
}
