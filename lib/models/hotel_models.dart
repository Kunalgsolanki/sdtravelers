class Hotel {
  const Hotel({
    required this.id,
    required this.name,
    required this.city,
    required this.location,
    required this.description,
    required this.imageAssets,
    required this.starRating,
    required this.userRating,
    required this.reviewCount,
    required this.pricePerNight,
    required this.originalPrice,
    required this.roomType,
    required this.amenities,
    required this.propertyType,
    required this.breakfastIncluded,
    required this.freeCancellation,
    required this.guestCapacity,
    required this.distanceDescription,
    required this.isFeatured,
    required this.rooms,
  });

  final String id;
  final String name;
  final String city;
  final String location;
  final String description;
  final List<String> imageAssets;
  final int starRating;
  final double userRating;
  final int reviewCount;
  final int pricePerNight;
  final int originalPrice;
  final String roomType;
  final List<String> amenities;
  final String propertyType;
  final bool breakfastIncluded;
  final bool freeCancellation;
  final int guestCapacity;
  final String distanceDescription;
  final bool isFeatured;
  final List<HotelRoom> rooms;

  String get thumbnailAsset => imageAssets.first;
  int get discountPercentage =>
      (((originalPrice - pricePerNight) / originalPrice) * 100).round();
  String get ratingLabel => switch (userRating) {
    >= 4.7 => 'Exceptional',
    >= 4.4 => 'Excellent',
    >= 4.0 => 'Very good',
    _ => 'Good',
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'location': location,
    'description': description,
    'imageAssets': imageAssets,
    'starRating': starRating,
    'userRating': userRating,
    'reviewCount': reviewCount,
    'pricePerNight': pricePerNight,
    'originalPrice': originalPrice,
    'roomType': roomType,
    'amenities': amenities,
    'propertyType': propertyType,
    'breakfastIncluded': breakfastIncluded,
    'freeCancellation': freeCancellation,
    'guestCapacity': guestCapacity,
    'distanceDescription': distanceDescription,
    'isFeatured': isFeatured,
    'rooms': rooms.map((room) => room.toJson()).toList(),
  };

  factory Hotel.fromJson(Map<String, dynamic> json) => Hotel(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    city: json['city'] as String? ?? '',
    location: json['location'] as String? ?? '',
    description: json['description'] as String? ?? '',
    imageAssets: List<String>.from(json['imageAssets'] as List? ?? const []),
    starRating: json['starRating'] as int? ?? 0,
    userRating: (json['userRating'] as num?)?.toDouble() ?? 0,
    reviewCount: json['reviewCount'] as int? ?? 0,
    pricePerNight: json['pricePerNight'] as int? ?? 0,
    originalPrice: json['originalPrice'] as int? ?? 0,
    roomType: json['roomType'] as String? ?? '',
    amenities: List<String>.from(json['amenities'] as List? ?? const []),
    propertyType: json['propertyType'] as String? ?? '',
    breakfastIncluded: json['breakfastIncluded'] as bool? ?? false,
    freeCancellation: json['freeCancellation'] as bool? ?? false,
    guestCapacity: json['guestCapacity'] as int? ?? 0,
    distanceDescription: json['distanceDescription'] as String? ?? '',
    isFeatured: json['isFeatured'] as bool? ?? false,
    rooms: (json['rooms'] as List? ?? const [])
        .map((room) => HotelRoom.fromJson(room as Map<String, dynamic>))
        .toList(),
  );
}

class HotelRoom {
  const HotelRoom({
    required this.name,
    required this.description,
    required this.imageAsset,
    required this.pricePerNight,
    required this.originalPrice,
    required this.maxGuests,
    required this.bedDescription,
    required this.benefits,
  });

  final String name;
  final String description;
  final String imageAsset;
  final int pricePerNight;
  final int originalPrice;
  final int maxGuests;
  final String bedDescription;
  final List<String> benefits;

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'imageAsset': imageAsset,
    'pricePerNight': pricePerNight,
    'originalPrice': originalPrice,
    'maxGuests': maxGuests,
    'bedDescription': bedDescription,
    'benefits': benefits,
  };

  factory HotelRoom.fromJson(Map<String, dynamic> json) => HotelRoom(
    name: json['name'] as String? ?? '',
    description: json['description'] as String? ?? '',
    imageAsset: json['imageAsset'] as String? ?? '',
    pricePerNight: json['pricePerNight'] as int? ?? 0,
    originalPrice: json['originalPrice'] as int? ?? 0,
    maxGuests: json['maxGuests'] as int? ?? 0,
    bedDescription: json['bedDescription'] as String? ?? '',
    benefits: List<String>.from(json['benefits'] as List? ?? const []),
  );
}

class HotelSearchCriteria {
  const HotelSearchCriteria({
    required this.destination,
    required this.checkIn,
    required this.checkOut,
    required this.rooms,
    required this.guests,
    this.priceRange = HotelPriceRange.any,
  });

  final String destination;
  final DateTime checkIn;
  final DateTime checkOut;
  final int rooms;
  final int guests;
  final HotelPriceRange priceRange;

  int get nights => checkOut.difference(checkIn).inDays.clamp(1, 365);

  Map<String, dynamic> toJson() => {
    'destination': destination,
    'checkIn': checkIn.toIso8601String(),
    'checkOut': checkOut.toIso8601String(),
    'rooms': rooms,
    'guests': guests,
    'priceRange': priceRange.name,
  };

  factory HotelSearchCriteria.fromJson(Map<String, dynamic> json) =>
      HotelSearchCriteria(
        destination: json['destination'] as String? ?? '',
        checkIn: DateTime.parse(json['checkIn'] as String),
        checkOut: DateTime.parse(json['checkOut'] as String),
        rooms: json['rooms'] as int? ?? 1,
        guests: json['guests'] as int? ?? 1,
        priceRange: HotelPriceRange.values.firstWhere(
          (e) => e.name == json['priceRange'],
          orElse: () => HotelPriceRange.any,
        ),
      );
}

class HotelDetailsArguments {
  const HotelDetailsArguments({required this.hotel, required this.criteria});

  final Hotel hotel;
  final HotelSearchCriteria criteria;
}

enum HotelSort { popularity, lowestPrice, highestRating }

enum HotelPriceRange { any, under5000, between5000And10000, luxury }

extension HotelPriceRangeDetails on HotelPriceRange {
  String get label => switch (this) {
    HotelPriceRange.any => 'Any budget',
    HotelPriceRange.under5000 => 'Under Rs 5,000',
    HotelPriceRange.between5000And10000 => 'Rs 5,000 - Rs 10,000',
    HotelPriceRange.luxury => 'Luxury Rs 10,000+',
  };

  bool includes(int price) => switch (this) {
    HotelPriceRange.any => true,
    HotelPriceRange.under5000 => price < 5000,
    HotelPriceRange.between5000And10000 => price >= 5000 && price <= 10000,
    HotelPriceRange.luxury => price > 10000,
  };
}

extension HotelSortLabel on HotelSort {
  String get label => switch (this) {
    HotelSort.popularity => 'Popular',
    HotelSort.lowestPrice => 'Lowest price',
    HotelSort.highestRating => 'Highest rated',
  };
}

String formatHotelPrice(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    final positionFromEnd = digits.length - index;
    buffer.write(digits[index]);
    if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
      buffer.write(',');
    }
  }
  return 'Rs $buffer';
}
