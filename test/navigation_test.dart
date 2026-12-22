import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:logoguard/main.dart';

Future<void> _signIn(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1280, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const LogoGuardApp());
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
  await tester.enterText(find.byKey(const Key('login-email')), 'user@example.com');
  await tester.enterText(find.byKey(const Key('login-password')), 'password123');
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('history screen opens without error', (WidgetTester tester) async {
    await _signIn(tester);
    expect(find.text('Hello, user'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-history')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Your scans'), findsOneWidget);
  });

  testWidgets('logo scan reaches result without error', (WidgetTester tester) async {
    await _signIn(tester);

    await tester.tap(find.byKey(const Key('home-logo-scan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-logo-camera')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-logo-sample')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('analyze-logo')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Logo assessment'), findsOneWidget);
  });

  testWidgets('product scan reaches result without error', (WidgetTester tester) async {
    await _signIn(tester);

    await tester.tap(find.byKey(const Key('home-product-scan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open-product-camera')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-product-sample')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('analyze-product')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Product assessment'), findsOneWidget);

    await tester.tap(find.byKey(const Key('go-price-compare')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('seller-price')), '7000');
    await tester.tap(find.byKey(const Key('compare-price')));
    await tester.pump();
    expect(find.text('Result: Above Reference'), findsOneWidget);
  });
}
