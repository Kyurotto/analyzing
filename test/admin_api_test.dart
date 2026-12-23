import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:logoguard/app/admin_api.dart';

void main() {
  test('login stores token and role', () async {
    final api = AdminApi(
      baseUrl: 'http://test',
      client: MockClient((request) async => Response(
        jsonEncode({'access_token': 'tok', 'user': {'name': 'Admin', 'role': 'admin'}}),
        200,
      )),
    );
    await api.login('admin@example.com', 'secret123');
    expect(api.token, 'tok');
    expect(api.role, 'admin');
    expect(api.email, 'admin@example.com');
  });

  test('admin error detail is surfaced', () async {
    final api = AdminApi(
      baseUrl: 'http://test',
      client: MockClient((request) async => Response(jsonEncode({'detail': 'Admin access required'}), 403)),
    );
    expect(
      api.stats(),
      throwsA(isA<AdminApiException>().having((e) => e.message, 'message', 'Admin access required')),
    );
  });

  test('updatePrice sends PUT with auth and values', () async {
    late Request seen;
    final api = AdminApi(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        seen = request;
        return Response(jsonEncode({'price_id': 4, 'min_price': 5000, 'max_price': 6500}), 200);
      }),
    );
    api.token = 'tok';
    final row = await api.updatePrice(4, 5000, 6500, conditionLabel: 'new', source: 'admin');
    expect(seen.method, 'PUT');
    expect(seen.url.path, '/api/admin/prices/4');
    expect(seen.headers['Authorization'], 'Bearer tok');
    expect(jsonDecode(seen.body), {'min_price': 5000.0, 'max_price': 6500.0, 'condition_label': 'new', 'source': 'admin'});
    expect(row['price_id'], 4);
  });

  test('list endpoints parse lists', () async {
    final api = AdminApi(
      baseUrl: 'http://test',
      client: MockClient((request) async => Response(jsonEncode([{'price_id': 1}]), 200)),
    );
    final rows = await api.prices();
    expect(rows.single['price_id'], 1);
  });
}
