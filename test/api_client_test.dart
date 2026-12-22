import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:logoguard/app/api_client.dart';
import 'package:logoguard/app/app_state.dart';

void main() {
  test('login parses token and user', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async => Response(
        jsonEncode({'access_token': 'tok', 'user': {'name': 'Tester'}}),
        200,
      )),
    );
    final data = await api.login('user@example.com', 'secret123');
    expect(data['access_token'], 'tok');
    expect(data['user']['name'], 'Tester');
  });

  test('api error detail is surfaced', () async {
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async => Response(
        jsonEncode({'detail': 'Invalid credentials'}),
        401,
      )),
    );
    expect(api.login('user@example.com', 'bad'), throwsA(isA<ApiException>().having(
      (e) => e.message,
      'message',
      'Invalid credentials',
    )));
  });

  test('price compare scan posts seller price as query with auth', () async {
    late Request seen;
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        seen = request;
        return Response(jsonEncode({'result': 'Within Reference'}), 200);
      }),
    );
    api.token = 'tok';
    final data = await api.priceCompareScan('12', 5000);
    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/price-compare/scan/12');
    expect(seen.url.queryParameters['seller_price'], '5000.0');
    expect(seen.headers['Authorization'], 'Bearer tok');
    expect(data['result'], 'Within Reference');
  });

  test('detect product sends multipart with category and auth', () async {
    late Request seen;
    final api = ApiClient(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        seen = request;
        return Response(jsonEncode({'assessment': 'Potentially Original'}), 200);
      }),
    );
    api.token = 'tok';
    final data = await api.detectProduct('p.png', [1, 2, 3], 'Shoes');
    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/product-detect');
    expect(seen.headers['Authorization'], 'Bearer tok');
    expect(seen.headers['content-type'], contains('multipart/form-data'));
    final body = latin1.decode(seen.bodyBytes);
    expect(body, contains('name="category"'));
    expect(body, contains('Shoes'));
    expect(body, contains('filename="p.png"'));
    expect(data['assessment'], 'Potentially Original');
  });

  test('history rows map to scan records', () {
    final record = ScanRecord.fromApi({
      'id': 12,
      'type': 'product',
      'brand': 'Nike',
      'category': 'Shoes',
      'label': 'Air Force 1',
      'assessment': 'Potentially Fake',
      'confidence': 91,
      'ref_min_price': '4500.00',
      'ref_max_price': '6000.00',
      'seller_price': 7000,
      'created_at': '2026-12-22T10:00:00Z',
    });
    expect(record.id, '12');
    expect(record.assessment, ScanAssessment.fake);
    expect(record.priceRange, '₱4500–₱6000');
    expect(record.comparison, 'Above Reference');
  });
}
