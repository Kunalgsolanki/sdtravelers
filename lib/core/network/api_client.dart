import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

typedef ApiJson = Map<String, Object?>;
typedef ApiQuery = Map<String, Object?>;

/// Abstraction over REST API communication so repositories remain testable.
abstract interface class ApiClient {
  Future<Object?> get(String path, {ApiQuery query = const {}});
  Future<Object?> post(String path, {Object? body});
  Future<Object?> put(String path, {Object? body});
  Future<void> delete(String path);
}

/// Uniform API error thrown when an HTTP request fails or returns non-2xx.
class HttpApiException implements Exception {
  const HttpApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'API request failed ($statusCode): $message';
}

/// Cross-platform REST client built on `package:http`.
class HttpApiClient implements ApiClient {
  HttpApiClient({
    required String baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
  }) : _baseUri = Uri.parse(baseUrl),
       _client = client ?? http.Client();

  final Uri _baseUri;
  final http.Client _client;
  final Duration timeout;

  @override
  Future<Object?> get(String path, {ApiQuery query = const {}}) =>
      _send('GET', path, query: query);

  @override
  Future<Object?> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  @override
  Future<Object?> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  @override
  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  Uri _buildUri(String path, ApiQuery query) {
    final basePath = _baseUri.path.replaceFirst(RegExp(r'/+$'), '');
    final endpointPath = path.replaceFirst(RegExp(r'^/+'), '');
    final resolvedUri = _baseUri.replace(path: '$basePath/$endpointPath');
    return resolvedUri.replace(
      queryParameters: {
        ...resolvedUri.queryParameters,
        ...query.map((key, value) => MapEntry(key, value.toString())),
      },
    );
  }

  Future<Object?> _send(
    String method,
    String path, {
    ApiQuery query = const {},
    Object? body,
  }) async {
    final uri = _buildUri(path, query);
    final headers = <String, String>{'Accept': 'application/json'};
    final String? encodedBody;
    if (body != null) {
      headers['Content-Type'] = 'application/json';
      encodedBody = jsonEncode(body);
    } else {
      encodedBody = null;
    }

    final http.Response response;
    switch (method) {
      case 'GET':
        response = await _client.get(uri, headers: headers).timeout(timeout);
      case 'POST':
        response = await _client
            .post(uri, headers: headers, body: encodedBody)
            .timeout(timeout);
      case 'PUT':
        response = await _client
            .put(uri, headers: headers, body: encodedBody)
            .timeout(timeout);
      case 'DELETE':
        response = await _client
            .delete(uri, headers: headers, body: encodedBody)
            .timeout(timeout);
      default:
        throw UnsupportedError('Unsupported HTTP method: $method');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpApiException(
        response.statusCode,
        response.body.isEmpty ? (response.reasonPhrase ?? 'Error') : response.body,
      );
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  void close() => _client.close();
}
