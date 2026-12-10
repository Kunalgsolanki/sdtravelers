import 'dart:convert';

import '../models/travel_booking_draft.dart';
import 'local_storage_service.dart';

class TravelBookingStorageService {
  static const _storageKey = 'sd_travelers_shared_bookings';

  TravelBookingStorageService({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  final LocalStorageService _storage;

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

  Future<void> saveBookings(List<TravelBookingDraft> bookings) async {
    final encoded = jsonEncode(
      bookings.map((booking) => booking.toJson()).toList(),
    );
    final saved = await _storage.saveString(_storageKey, encoded);
    if (!saved) throw StateError('Could not save bookings.');
  }
}
