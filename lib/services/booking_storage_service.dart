import 'dart:convert';

import '../models/flight_booking_models.dart';
import 'local_storage_service.dart';

/// Persists confirmed bookings under `sd_travelers_bookings` in
/// `SharedPreferences`, appending new bookings without overwriting history.
class BookingStorageService {
  static const bookingsKey = 'sd_travelers_bookings';

  BookingStorageService({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  final LocalStorageService _storage;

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
