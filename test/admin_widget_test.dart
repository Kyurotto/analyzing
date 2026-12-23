import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:http/testing.dart';
import 'package:logoguard/app/admin_api.dart';
import 'package:logoguard/screens/admin/admin_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('non-admin login is rejected', (tester) async {
    final api = AdminApi(
      baseUrl: 'http://test',
      client: MockClient((request) async => Response(
        jsonEncode({'access_token': 'tok', 'user': {'name': 'User', 'role': 'user'}}),
        200,
      )),
    );
    await tester.pumpWidget(MaterialApp(home: AdminRoot(api: api)));
    await tester.enterText(find.byKey(const Key('admin-email')), 'user@example.com');
    await tester.enterText(find.byKey(const Key('admin-password')), 'password123');
    await tester.tap(find.byKey(const Key('admin-login-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Admin access required'), findsOneWidget);
  });

  testWidgets('admin login shows dashboard tabs', (tester) async {
    final api = AdminApi(
      baseUrl: 'http://test',
      client: MockClient((request) async {
        final path = request.url.path;
        if (path == '/api/login') {
          return Response(jsonEncode({'access_token': 'tok', 'user': {'name': 'Admin', 'role': 'admin'}}), 200);
        }
        if (path == '/api/admin/stats') {
          return Response(jsonEncode({'users': 2, 'logo_scans': 1, 'product_scans': 3, 'products': 5, 'prices': 5, 'comparisons': 1}), 200);
        }
        if (path == '/api/admin/users') {
          return Response(jsonEncode([{'id': 1, 'email': 'admin@example.com', 'name': 'Admin', 'role': 'admin'}]), 200);
        }
        if (path == '/api/admin/scans') {
          return Response(jsonEncode([{'id': 1, 'type': 'logo', 'brand': 'Nike', 'model': 'Swoosh', 'user_email': 'user@example.com', 'assessment': 'Potentially Original', 'confidence': 96}]), 200);
        }
        if (path == '/api/admin/prices') {
          return Response(jsonEncode([{'price_id': 7, 'brand': 'Nike', 'category': 'Shoes', 'model_name': 'Air Force 1', 'min_price': 4500, 'max_price': 6000, 'condition_label': 'new', 'source': 'seed'}]), 200);
        }
        return Response(jsonEncode({'detail': 'not found'}), 404);
      }),
    );
    await tester.pumpWidget(MaterialApp(home: AdminRoot(api: api)));
    await tester.enterText(find.byKey(const Key('admin-email')), 'admin@example.com');
    await tester.enterText(find.byKey(const Key('admin-password')), 'password123');
    await tester.tap(find.byKey(const Key('admin-login-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('LogoGuard Admin'), findsOneWidget);
    expect(find.text('Users'), findsWidgets);
    expect(find.text('Recent scans'), findsOneWidget);
    expect(find.text('Prices'), findsOneWidget);
    expect(find.text('5'), findsWidgets);
  });
}
