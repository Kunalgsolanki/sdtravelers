/// Centralized API endpoints for SD Travelers backend services.
abstract final class ApiEndpoints {
  static const String baseUrl = 'https://api.sdtravelers.example/v1';
  static const String flightSearch = '/flights/search';
  static const String hotelSearch = '/hotels/search';

  static String travelProductSearch(String kind) =>
      '/travel-products/$kind/search';
}
