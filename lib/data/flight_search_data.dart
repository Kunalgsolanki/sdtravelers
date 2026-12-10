import '../models/flight_search_models.dart';

class FlightSearchData {
  const FlightSearchData._();

  static const cities = <FlightCity>[
    FlightCity(
      name: 'New Delhi',
      code: 'DEL',
      airport: 'Indira Gandhi International Airport',
      state: 'Delhi',
    ),
    FlightCity(
      name: 'Goa',
      code: 'GOI',
      airport: 'Manohar International Airport',
      state: 'Goa',
    ),
    FlightCity(
      name: 'Ahmedabad',
      code: 'AMD',
      airport: 'Sardar Vallabhbhai Patel International Airport',
      state: 'Gujarat',
    ),
    FlightCity(
      name: 'Mumbai',
      code: 'BOM',
      airport: 'Chhatrapati Shivaji Maharaj International Airport',
      state: 'Maharashtra',
    ),
    FlightCity(
      name: 'Bengaluru',
      code: 'BLR',
      airport: 'Kempegowda International Airport',
      state: 'Karnataka',
    ),
    FlightCity(
      name: 'Jaipur',
      code: 'JAI',
      airport: 'Jaipur International Airport',
      state: 'Rajasthan',
    ),
  ];

  static const flights = <FlightOffer>[
    FlightOffer(
      originCode: 'DEL',
      destinationCode: 'GOI',
      airline: 'IndiGo',
      flightNumber: '6E 2137',
      departureTime: '06:10',
      arrivalTime: '08:25',
      duration: '2h 15m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 6662,
      seatsLeft: 5,
      offerLabel: '12% off with card offers',
    ),
    FlightOffer(
      originCode: 'DEL',
      destinationCode: 'GOI',
      airline: 'Akasa Air',
      flightNumber: 'QP 1350',
      departureTime: '09:00',
      arrivalTime: '11:20',
      duration: '2h 20m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 6850,
      seatsLeft: 4,
    ),
    FlightOffer(
      originCode: 'DEL',
      destinationCode: 'GOI',
      airline: 'Air India',
      flightNumber: 'AI 881',
      departureTime: '11:10',
      arrivalTime: '14:05',
      duration: '2h 55m',
      stops: 1,
      stopLabel: '1 stop · Mumbai',
      price: 7240,
      offerLabel: 'Free date change',
    ),
    FlightOffer(
      originCode: 'DEL',
      destinationCode: 'GOI',
      airline: 'SpiceJet',
      flightNumber: 'SG 8185',
      departureTime: '17:45',
      arrivalTime: '20:05',
      duration: '2h 20m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 7580,
      seatsLeft: 3,
    ),
    FlightOffer(
      originCode: 'AMD',
      destinationCode: 'DEL',
      airline: 'IndiGo',
      flightNumber: '6E 6425',
      departureTime: '00:50',
      arrivalTime: '12:25',
      duration: '11h 35m',
      stops: 1,
      stopLabel: '1 stop · Mumbai',
      price: 6662,
      seatsLeft: 6,
      offerLabel: '12% off with card offers',
    ),
    FlightOffer(
      originCode: 'AMD',
      destinationCode: 'DEL',
      airline: 'Air India',
      flightNumber: 'AI 532',
      departureTime: '09:20',
      arrivalTime: '10:55',
      duration: '1h 35m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 7040,
      offerLabel: 'Free date change',
    ),
    FlightOffer(
      originCode: 'AMD',
      destinationCode: 'DEL',
      airline: 'Akasa Air',
      flightNumber: 'QP 1333',
      departureTime: '18:20',
      arrivalTime: '19:55',
      duration: '1h 35m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 7350,
      seatsLeft: 2,
    ),
    FlightOffer(
      originCode: 'DEL',
      destinationCode: 'BOM',
      airline: 'IndiGo',
      flightNumber: '6E 6031',
      departureTime: '07:15',
      arrivalTime: '09:25',
      duration: '2h 10m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 5890,
      seatsLeft: 8,
    ),
    FlightOffer(
      originCode: 'DEL',
      destinationCode: 'BOM',
      airline: 'Air India',
      flightNumber: 'AI 887',
      departureTime: '14:30',
      arrivalTime: '16:45',
      duration: '2h 15m',
      stops: 0,
      stopLabel: 'Non stop',
      price: 6320,
    ),
  ];

  static List<FlightOffer> flightsFor(
    FlightCity origin,
    FlightCity destination,
  ) {
    return flights
        .where(
          (flight) =>
              flight.originCode == origin.code &&
              flight.destinationCode == destination.code,
        )
        .toList();
  }
}
