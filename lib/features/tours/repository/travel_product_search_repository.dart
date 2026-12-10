import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../data/travel_product_search_data.dart';
import '../models/tour_models.dart';

/// Repository contract for bus, train, and travel product search.
abstract interface class TravelProductSearchRepository {
  Future<List<TravelSearchListing>> search(
    TravelProductSearchCriteria criteria,
  );
}

class MockTravelProductSearchRepository
    implements TravelProductSearchRepository {
  const MockTravelProductSearchRepository();

  @override
  Future<List<TravelSearchListing>> search(
    TravelProductSearchCriteria criteria,
  ) async => TravelProductSearchData.search(criteria);
}

class ApiTravelProductSearchRepository
    implements TravelProductSearchRepository {
  const ApiTravelProductSearchRepository({required this.client});

  final ApiClient client;

  @override
  Future<List<TravelSearchListing>> search(
    TravelProductSearchCriteria criteria,
  ) async {
    final response = await client.post(
      ApiEndpoints.travelProductSearch(criteria.kind.name),
      body: criteria.toJson(),
    );
    final payload = response is Map<String, dynamic>
        ? response['results']
        : response;
    if (payload is! List) {
      throw const FormatException('Travel product response must be a list.');
    }
    return payload
        .map(
          (item) => TravelSearchListing.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }
}
