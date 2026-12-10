import 'dart:convert';

import '../../../core/services/storage_service.dart';
import '../models/account_models.dart';

/// Repository contract for persisted traveller, document, price-alert, and
/// account preference records.
abstract interface class AccountRepository {
  Future<List<SavedTraveller>> loadTravellers();
  Future<void> saveTravellers(List<SavedTraveller> travellers);
  Future<List<TravelDocument>> loadDocuments();
  Future<void> saveDocuments(List<TravelDocument> documents);
  Future<List<PriceAlert>> loadPriceAlerts();
  Future<void> savePriceAlerts(List<PriceAlert> alerts);
  Future<AccountPreferences> loadPreferences();
  Future<void> savePreferences(AccountPreferences preferences);
}

class LocalAccountRepository implements AccountRepository {
  LocalAccountRepository({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  static const _travellersKey = 'sd_saved_travellers';
  static const _documentsKey = 'sd_travel_documents';
  static const _priceAlertsKey = 'sd_price_alerts';
  static const _preferencesKey = 'sd_account_preferences';

  final LocalStorageService _storage;

  @override
  Future<List<SavedTraveller>> loadTravellers() =>
      _readList(_travellersKey, SavedTraveller.fromJson);

  @override
  Future<void> saveTravellers(List<SavedTraveller> travellers) => _saveList(
    _travellersKey,
    travellers.map((item) => item.toJson()).toList(),
  );

  @override
  Future<List<TravelDocument>> loadDocuments() =>
      _readList(_documentsKey, TravelDocument.fromJson);

  @override
  Future<void> saveDocuments(List<TravelDocument> documents) =>
      _saveList(_documentsKey, documents.map((item) => item.toJson()).toList());

  @override
  Future<List<PriceAlert>> loadPriceAlerts() =>
      _readList(_priceAlertsKey, PriceAlert.fromJson);

  @override
  Future<void> savePriceAlerts(List<PriceAlert> alerts) =>
      _saveList(_priceAlertsKey, alerts.map((item) => item.toJson()).toList());

  @override
  Future<AccountPreferences> loadPreferences() async {
    final raw = await _storage.getString(_preferencesKey);
    if (raw == null || raw.isEmpty) return const AccountPreferences();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Account preferences must be a JSON object.');
    }
    return AccountPreferences.fromJson(decoded);
  }

  @override
  Future<void> savePreferences(AccountPreferences preferences) async {
    final saved = await _storage.saveString(
      _preferencesKey,
      jsonEncode(preferences.toJson()),
    );
    if (!saved) throw StateError('Could not save account preferences.');
  }

  Future<List<T>> _readList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final raw = await _storage.getString(key);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw FormatException('$key must be a JSON array.');
    }
    return decoded.map((entry) {
      if (entry is! Map<String, dynamic>) {
        throw FormatException('Entries in $key must be JSON objects.');
      }
      return fromJson(entry);
    }).toList();
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> value) async {
    final saved = await _storage.saveString(key, jsonEncode(value));
    if (!saved) throw StateError('Could not save account data.');
  }
}
