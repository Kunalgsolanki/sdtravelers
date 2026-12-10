class WebsiteHotel {
  const WebsiteHotel({
    required this.id,
    required this.name,
    required this.city,
    required this.location,
    required this.rating,
    required this.stars,
    required this.pricePerNight,
    required this.originalPrice,
    required this.imagePath,
    required this.tag,
    required this.rooms,
    required this.amenities,
  });

  final String id;
  final String name;
  final String city;
  final String location;
  final String rating;
  final int stars;
  final int pricePerNight;
  final int originalPrice;
  final String imagePath;
  final String tag;
  final List<WebsiteHotelRoom> rooms;
  final List<String> amenities;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'location': location,
    'rating': rating,
    'stars': stars,
    'pricePerNight': pricePerNight,
    'originalPrice': originalPrice,
    'imagePath': imagePath,
    'tag': tag,
    'rooms': rooms.map((room) => room.toJson()).toList(),
    'amenities': amenities,
  };

  factory WebsiteHotel.fromJson(Map<String, dynamic> json) => WebsiteHotel(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    city: json['city'] as String? ?? '',
    location: json['location'] as String? ?? '',
    rating: json['rating'] as String? ?? '',
    stars: json['stars'] as int? ?? 0,
    pricePerNight: json['pricePerNight'] as int? ?? 0,
    originalPrice: json['originalPrice'] as int? ?? 0,
    imagePath: json['imagePath'] as String? ?? '',
    tag: json['tag'] as String? ?? '',
    rooms: (json['rooms'] as List? ?? const [])
        .map((room) => WebsiteHotelRoom.fromJson(room as Map<String, dynamic>))
        .toList(),
    amenities: List<String>.from(json['amenities'] as List? ?? const []),
  );
}

class WebsiteHotelRoom {
  const WebsiteHotelRoom({
    required this.name,
    required this.bedInfo,
    required this.pricePerNight,
    required this.perks,
  });

  final String name;
  final String bedInfo;
  final int pricePerNight;
  final String perks;

  Map<String, dynamic> toJson() => {
    'name': name,
    'bedInfo': bedInfo,
    'pricePerNight': pricePerNight,
    'perks': perks,
  };

  factory WebsiteHotelRoom.fromJson(Map<String, dynamic> json) =>
      WebsiteHotelRoom(
        name: json['name'] as String? ?? '',
        bedInfo: json['bedInfo'] as String? ?? '',
        pricePerNight: json['pricePerNight'] as int? ?? 0,
        perks: json['perks'] as String? ?? '',
      );
}

class WebsiteBusRoute {
  const WebsiteBusRoute({
    required this.id,
    required this.operatorName,
    required this.busType,
    required this.fromCity,
    required this.toCity,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.price,
    required this.rating,
    required this.seatsAvailable,
    required this.hasLadiesSeat,
    required this.hasLiveGps,
  });

  final String id;
  final String operatorName;
  final String busType;
  final String fromCity;
  final String toCity;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int price;
  final String rating;
  final int seatsAvailable;
  final bool hasLadiesSeat;
  final bool hasLiveGps;

  Map<String, dynamic> toJson() => {
    'id': id,
    'operatorName': operatorName,
    'busType': busType,
    'fromCity': fromCity,
    'toCity': toCity,
    'departureTime': departureTime,
    'arrivalTime': arrivalTime,
    'duration': duration,
    'price': price,
    'rating': rating,
    'seatsAvailable': seatsAvailable,
    'hasLadiesSeat': hasLadiesSeat,
    'hasLiveGps': hasLiveGps,
  };

  factory WebsiteBusRoute.fromJson(Map<String, dynamic> json) =>
      WebsiteBusRoute(
        id: json['id'] as String? ?? '',
        operatorName: json['operatorName'] as String? ?? '',
        busType: json['busType'] as String? ?? '',
        fromCity: json['fromCity'] as String? ?? '',
        toCity: json['toCity'] as String? ?? '',
        departureTime: json['departureTime'] as String? ?? '',
        arrivalTime: json['arrivalTime'] as String? ?? '',
        duration: json['duration'] as String? ?? '',
        price: json['price'] as int? ?? 0,
        rating: json['rating'] as String? ?? '',
        seatsAvailable: json['seatsAvailable'] as int? ?? 0,
        hasLadiesSeat: json['hasLadiesSeat'] as bool? ?? false,
        hasLiveGps: json['hasLiveGps'] as bool? ?? false,
      );
}

class WebsiteTourPackage {
  const WebsiteTourPackage({
    required this.id,
    required this.title,
    required this.destination,
    required this.durationLabel,
    required this.style,
    required this.badge,
    required this.travellersCount,
    required this.basePrice,
    required this.originalPrice,
    required this.imagePath,
    required this.itinerary,
    this.country = 'India',
    this.rating = '4.8',
  });

  final String id;
  final String title;
  final String destination;
  final String durationLabel;
  final String style;
  final String badge;
  final String travellersCount;
  final int basePrice;
  final int originalPrice;
  final String imagePath;
  final List<String> itinerary;
  final String country;
  final String rating;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'destination': destination,
    'durationLabel': durationLabel,
    'style': style,
    'badge': badge,
    'travellersCount': travellersCount,
    'basePrice': basePrice,
    'originalPrice': originalPrice,
    'imagePath': imagePath,
    'itinerary': itinerary,
    'country': country,
    'rating': rating,
  };

  factory WebsiteTourPackage.fromJson(Map<String, dynamic> json) =>
      WebsiteTourPackage(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        destination: json['destination'] as String? ?? '',
        durationLabel: json['durationLabel'] as String? ?? '',
        style: json['style'] as String? ?? '',
        badge: json['badge'] as String? ?? '',
        travellersCount: json['travellersCount'] as String? ?? '',
        basePrice: json['basePrice'] as int? ?? 0,
        originalPrice: json['originalPrice'] as int? ?? 0,
        imagePath: json['imagePath'] as String? ?? '',
        itinerary: List<String>.from(json['itinerary'] as List? ?? const []),
        country: json['country'] as String? ?? 'India',
        rating: json['rating'] as String? ?? '4.8',
      );
}
