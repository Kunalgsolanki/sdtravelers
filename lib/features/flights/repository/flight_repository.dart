import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/flight_search_data.dart';
import '../models/flight_models.dart';

/// Repository contract for flight search results and available airports/cities.
abstract interface class FlightSearchRepository {
  List<FlightCity> get cities;
  List<FlightOffer> seedFlightsFor(FlightSearchCriteria criteria);
  Future<List<FlightOffer>> searchFlights(FlightSearchCriteria criteria);
}

class MockFlightSearchRepository implements FlightSearchRepository {
  const MockFlightSearchRepository();

  @override
  List<FlightCity> get cities => FlightSearchData.cities;

  @override
  List<FlightOffer> seedFlightsFor(FlightSearchCriteria criteria) =>
      FlightSearchData.flightsFor(
        criteria.firstSegment.origin,
        criteria.firstSegment.destination,
      );

  @override
  Future<List<FlightOffer>> searchFlights(
    FlightSearchCriteria criteria,
  ) async => seedFlightsFor(criteria);
}

class ApiFlightSearchRepository implements FlightSearchRepository {
  const ApiFlightSearchRepository({
    required this.client,
    required this.cities,
  });

  final ApiClient client;
  @override
  final List<FlightCity> cities;

  @override
  List<FlightOffer> seedFlightsFor(FlightSearchCriteria criteria) => const [];

  @override
  Future<List<FlightOffer>> searchFlights(
    FlightSearchCriteria criteria,
  ) async {
    final response = await client.post(
      ApiEndpoints.flightSearch,
      body: criteria.toJson(),
    );
    final payload = response is Map<String, dynamic>
        ? response['results']
        : response;
    if (payload is! List) {
      throw const FormatException('Flight search response must be a list.');
    }
    return payload
        .map((item) => FlightOffer.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

/// Repository contract for persisted flight booking history.
abstract interface class FlightBookingRepository {
  Future<List<FlightBookingRecord>> loadBookings();
  Future<List<FlightBookingRecord>> appendBooking(FlightBookingRecord booking);
  Future<List<FlightBookingRecord>> updateBooking(FlightBookingRecord booking);
}

/// Persists confirmed flight bookings under `sd_travelers_bookings` via
/// `GetStorageService`, appending new bookings without overwriting history.
class LocalFlightBookingRepository implements FlightBookingRepository {
  LocalFlightBookingRepository({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  static const String bookingsKey = 'sd_travelers_bookings';
  final LocalStorageService _storage;

  @override
  Future<List<FlightBookingRecord>> loadBookings() async {
    final raw = await _storage.getString(bookingsKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Stored bookings must be a JSON list.');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Stored booking must be a JSON object.');
      }
      return FlightBookingRecord.fromJson(item);
    }).toList();
  }

  @override
  Future<List<FlightBookingRecord>> appendBooking(
    FlightBookingRecord booking,
  ) async {
    final existing = await loadBookings();
    final updated = [
      booking,
      ...existing.where((b) => b.bookingId != booking.bookingId),
    ];
    await _saveList(updated);
    return updated;
  }

  @override
  Future<List<FlightBookingRecord>> updateBooking(
    FlightBookingRecord updatedRecord,
  ) async {
    final existing = await loadBookings();
    final updated = existing
        .map((b) => b.bookingId == updatedRecord.bookingId ? updatedRecord : b)
        .toList();
    await _saveList(updated);
    return updated;
  }

  Future<void> _saveList(List<FlightBookingRecord> bookings) async {
    final saved = await _storage.saveString(
      bookingsKey,
      jsonEncode(bookings.map((b) => b.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save bookings.');
  }
}
