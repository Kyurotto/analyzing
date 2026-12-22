import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ApiUnavailable implements Exception {
  const ApiUnavailable();
}

class ApiClient {
  ApiClient({String? baseUrl, http.Client? client})
      : baseUrl = baseUrl ??
            const String.fromEnvironment('API_BASE_URL', defaultValue: ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> _send(http.BaseRequest request) async {
    if (baseUrl.isEmpty) throw const ApiUnavailable();
    try {
      final streamed = await _client.send(request).timeout(const Duration(seconds: 8));
      return _decode(await http.Response.fromStream(streamed));
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiUnavailable();
    } on http.ClientException {
      throw const ApiUnavailable();
    } on FormatException {
      throw const ApiException('Invalid server response');
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode >= 400) {
      try {
        final body = jsonDecode(response.body);
        final detail = body is Map ? body['detail'] : null;
        throw ApiException(detail?.toString() ?? 'Request failed (${response.statusCode})');
      } on FormatException {
        throw ApiException('Request failed (${response.statusCode})');
      }
    }
    if (response.body.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> _json(String method, String path, Object body) {
    final request = http.Request(method, _uri(path))
      ..headers.addAll(_headers())
      ..body = jsonEncode(body);
    return _send(request);
  }

  Future<Map<String, dynamic>> login(String email, String password) =>
      _json('POST', '/api/login', {'email': email, 'password': password});

  Future<Map<String, dynamic>> register(String name, String email, String password) =>
      _json('POST', '/api/register', {'name': name, 'email': email, 'password': password});

  Future<Map<String, dynamic>> history() {
    final request = http.Request('GET', _uri('/api/history'))..headers.addAll(_headers());
    return _send(request);
  }

  Future<Map<String, dynamic>> priceCompare(double sellerPrice, double min, double max) =>
      _json('POST', '/api/price-compare', {
        'seller_price': sellerPrice,
        'min_price': min,
        'max_price': max,
      });

  Future<Map<String, dynamic>> priceCompareScan(String scanId, double sellerPrice) {
    final request = http.Request(
      'POST',
      _uri('/api/price-compare/scan/$scanId', {'seller_price': sellerPrice.toString()}),
    )..headers.addAll(_headers());
    return _send(request);
  }

  Future<Map<String, dynamic>> _upload(
    String path,
    String filename,
    List<int> bytes, {
    String? category,
  }) {
    final request = http.MultipartRequest('POST', _uri(path));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (category != null) request.fields['category'] = category;
    request.files.add(http.MultipartFile.fromBytes('image', bytes, filename: filename));
    return _send(request);
  }

  Future<Map<String, dynamic>> detectLogo(String filename, List<int> bytes) =>
      _upload('/api/logo-detect', filename, bytes);

  Future<Map<String, dynamic>> detectProduct(String filename, List<int> bytes, String category) =>
      _upload('/api/product-detect', filename, bytes, category: category);
}

// One transparent pixel; the simulated camera has no real file to upload yet.
final List<int> sampleImageBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFAAH/q842iQAAAABJRU5ErkJggg==',
);
