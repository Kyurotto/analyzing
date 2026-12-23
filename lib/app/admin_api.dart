import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AdminApiException implements Exception {
  const AdminApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AdminApi {
  AdminApi({String? baseUrl, http.Client? client})
      : baseUrl = (baseUrl ??
                const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:8000'))
            .replaceFirst(RegExp(r'/+$'), ''),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;
  String? role;
  String? email;
  String? name;

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      final detail = decoded is Map ? decoded['detail'] : null;
      if (detail is String) return detail;
      if (detail is List && detail.isNotEmpty) {
        final first = detail.first;
        if (first is Map && first['msg'] != null) return first['msg'].toString();
      }
    } catch (_) {
      // Fall through to the status-code message.
    }
    return 'Request failed (${response.statusCode})';
  }

  Future<dynamic> _request(String method, String path, {Object? body}) async {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))..headers.addAll(_headers());
    if (body != null) request.body = jsonEncode(body);
    late http.Response response;
    try {
      final streamed = await _client.send(request).timeout(const Duration(seconds: 10));
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const AdminApiException('Server timed out');
    } on http.ClientException {
      throw const AdminApiException('Cannot reach server');
    }
    if (response.statusCode >= 400) throw AdminApiException(_errorMessage(response));
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const AdminApiException('Invalid server response');
    }
  }

  Future<Map<String, dynamic>> login(String emailInput, String password) async {
    final data = await _request('POST', '/api/login', body: {
      'email': emailInput,
      'password': password,
    }) as Map<String, dynamic>;
    final user = data['user'];
    token = data['access_token']?.toString();
    email = emailInput;
    name = user is Map ? user['name']?.toString() : null;
    role = user is Map ? user['role']?.toString() : null;
    return data;
  }

  Future<Map<String, dynamic>> stats() async =>
      Map<String, dynamic>.from(await _request('GET', '/api/admin/stats') as Map);

  Future<List<Map<String, dynamic>>> users() async => _list(await _request('GET', '/api/admin/users'));

  Future<List<Map<String, dynamic>>> scans({int limit = 100}) async =>
      _list(await _request('GET', '/api/admin/scans?limit=$limit'));

  Future<List<Map<String, dynamic>>> prices() async => _list(await _request('GET', '/api/admin/prices'));

  Future<Map<String, dynamic>> updatePrice(
    int priceId,
    double minPrice,
    double maxPrice, {
    String conditionLabel = 'new',
    String? source,
  }) async =>
      Map<String, dynamic>.from(await _request('PUT', '/api/admin/prices/$priceId', body: {
        'min_price': minPrice,
        'max_price': maxPrice,
        'condition_label': conditionLabel,
        'source': ?source,
      }) as Map);

  List<Map<String, dynamic>> _list(dynamic data) => data is List
      ? data.whereType<Map>().map((row) => Map<String, dynamic>.from(row)).toList()
      : const [];
}
