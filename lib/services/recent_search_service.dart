import 'local_storage_service.dart';
import '../utils/constants.dart';

class RecentSearchService {
  static const int maxSearches = 10;

  RecentSearchService({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  final LocalStorageService _storage;

  Future<List<String>> loadRecentSearches() async {
    return await _storage.getStringList(AppConstants.recentSearchesKey) ?? [];
  }

  Future<void> addSearch(String query) async {
    final normalizedQuery = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (normalizedQuery.isEmpty) return;

    final searches =
        await _storage.getStringList(AppConstants.recentSearchesKey) ?? [];
    searches.removeWhere(
      (search) => search.toLowerCase() == normalizedQuery.toLowerCase(),
    );
    searches.insert(0, normalizedQuery);
    if (searches.length > maxSearches) {
      searches.removeRange(maxSearches, searches.length);
    }

    final saved = await _storage.saveStringList(
      AppConstants.recentSearchesKey,
      searches,
    );
    if (!saved) {
      throw Exception('Could not save recent searches.');
    }
  }
}
