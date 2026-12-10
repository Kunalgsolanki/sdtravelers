import 'dart:convert';

import '../../../core/services/storage_service.dart';
import '../../../models/travel_booking_draft.dart';

/// Repository contract for shared non-flight booking persistence.
abstract interface class BookingRepository {
  Future<List<TravelBookingDraft>> loadBookings();
  Future<void> saveBookings(List<TravelBookingDraft> bookings);
}

/// GetStorage-backed persistence for hotels, buses, trains, and tours bookings.
class LocalBookingRepository implements BookingRepository {
  static const _storageKey = 'sd_travelers_shared_bookings';

  LocalBookingRepository({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  final LocalStorageService _storage;

  @override
  Future<List<TravelBookingDraft>> loadBookings() async {
    final raw = await _storage.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Stored bookings must be a JSON list.');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Stored booking must be a JSON object.');
      }
      return TravelBookingDraft.fromJson(item);
    }).toList();
  }

  @override
  Future<void> saveBookings(List<TravelBookingDraft> bookings) async {
    final encoded = jsonEncode(
      bookings.map((booking) => booking.toJson()).toList(),
    );
    final saved = await _storage.saveString(_storageKey, encoded);
    if (!saved) throw StateError('Could not save bookings.');
  }
}
