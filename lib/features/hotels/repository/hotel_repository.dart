import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../data/hotel_mock_data.dart';
import '../models/hotel_models.dart';

/// Repository contract for hotel search and property data.
abstract interface class HotelRepository {
  List<Hotel> get seedHotels;
  Future<List<Hotel>> searchHotels(HotelSearchCriteria criteria);
}

class MockHotelRepository implements HotelRepository {
  const MockHotelRepository();

  @override
  List<Hotel> get seedHotels => HotelMockData.hotels;

  @override
  Future<List<Hotel>> searchHotels(HotelSearchCriteria criteria) async =>
      seedHotels;
}

class ApiHotelRepository implements HotelRepository {
  const ApiHotelRepository({required this.client});

  final ApiClient client;

  @override
  List<Hotel> get seedHotels => const [];

  @override
  Future<List<Hotel>> searchHotels(HotelSearchCriteria criteria) async {
    final response = await client.post(
      ApiEndpoints.hotelSearch,
      body: criteria.toJson(),
    );
    final payload = response is Map<String, dynamic>
        ? response['results']
        : response;
    if (payload is! List) {
      throw const FormatException('Hotel search response must be a list.');
    }
    return payload
        .map((item) => Hotel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
