import '../models/travel_booking_draft.dart';
import '../models/travel_product_search.dart';

abstract final class TravelProductSearchData {
  static List<TravelSearchListing> search(
    TravelProductSearchCriteria criteria,
  ) {
    final isTrain = criteria.kind == TravelBookingKind.train;
    final from = criteria.origin;
    final to = criteria.destination;
    if (isTrain) {
      return [
        TravelSearchListing(
          id: 'train-rajdhani',
          title: 'Rajdhani Express',
          subtitle: '$from to $to · 6h 45m · AC Express',
          imageAsset: 'assets/images/photo-1602216056096-3b40cc0c9944.jpg',
          price: 1850,
          details: {
            'Train': '12951 · Rajdhani Express',
            'Departure': '06:10',
            'Arrival': '12:55',
            'Class': criteria.travelClass,
          },
        ),
        TravelSearchListing(
          id: 'train-intercity',
          title: 'Intercity Express',
          subtitle: '$from to $to · 8h 10m · Day service',
          imageAsset: 'assets/images/photo-1602216056096-3b40cc0c9944.jpg',
          price: 920,
          details: {
            'Train': '12933 · Intercity Express',
            'Departure': '08:20',
            'Arrival': '16:30',
            'Class': criteria.travelClass,
          },
        ),
        TravelSearchListing(
          id: 'train-superfast',
          title: 'Superfast Mail',
          subtitle: '$from to $to · 9h 05m · Daily',
          imageAsset: 'assets/images/photo-1602216056096-3b40cc0c9944.jpg',
          price: 760,
          details: {
            'Train': '19015 · Superfast Mail',
            'Departure': '20:15',
            'Arrival': '05:20',
            'Class': criteria.travelClass,
          },
        ),
      ];
    }

    return [
      _bus(
        id: 'bus-sd-royal',
        title: 'SD Travelers Royal Coach',
        operator: 'SD Travelers',
        type: 'Volvo 9600 Multi-Axle A/C Sleeper (2+1)',
        from: from,
        to: to,
        departure: '19:30',
        arrival: '05:45',
        duration: '10h 15m',
        price: 1150,
        seats: 26,
        rating: '4.9',
      ),
      _bus(
        id: 'bus-zingbus',
        title: 'Zingbus Maxx Luxury',
        operator: 'Zingbus',
        type: 'BharatBenz A/C Sleeper / Seater',
        from: from,
        to: to,
        departure: '20:45',
        arrival: '06:30',
        duration: '09h 45m',
        price: 1290,
        seats: 26,
        rating: '4.7',
      ),
      _bus(
        id: 'bus-intrcity',
        title: 'IntrCity SmartBus',
        operator: 'IntrCity',
        type: 'A/C Sleeper Private Cabin',
        from: from,
        to: to,
        departure: '22:15',
        arrival: '08:30',
        duration: '10h 15m',
        price: 1570,
        seats: 18,
        rating: '4.6',
      ),
      _bus(
        id: 'bus-vrl',
        title: 'VRL Travels Prime',
        operator: 'VRL Travels',
        type: 'Scania A/C Semi-Sleeper',
        from: from,
        to: to,
        departure: '21:30',
        arrival: '07:15',
        duration: '09h 45m',
        price: 1070,
        seats: 26,
        rating: '4.5',
      ),
      _bus(
        id: 'bus-gujarat-express',
        title: 'Gujarat Express Travels',
        operator: 'Gujarat Express',
        type: 'Non-A/C Executive Seater (2+2)',
        from: from,
        to: to,
        departure: '07:30',
        arrival: '16:45',
        duration: '09h 15m',
        price: 590,
        seats: 32,
        rating: '4.2',
      ),
      _bus(
        id: 'bus-ac-sleeper',
        title: 'Shreeji AC Sleeper',
        operator: 'Shreeji Travels',
        type: 'A/C Sleeper',
        from: from,
        to: to,
        departure: '21:30',
        arrival: '03:50',
        duration: '06h 20m',
        price: 899,
        seats: 18,
        rating: '4.4',
      ),
    ];
  }

  static TravelSearchListing _bus({
    required String id,
    required String title,
    required String operator,
    required String type,
    required String from,
    required String to,
    required String departure,
    required String arrival,
    required String duration,
    required int price,
    required int seats,
    required String rating,
  }) {
    return TravelSearchListing(
      id: id,
      title: title,
      subtitle: '$from to $to · $duration · $type',
      imageAsset: 'assets/images/volvo_royal_coach_exterior.png',
      price: price,
      details: {
        'Operator': operator,
        'Departure': departure,
        'Arrival': arrival,
        'Duration': duration,
        'Bus type': type,
        'Available seats': '$seats',
        'Rating': rating,
      },
    );
  }
}
