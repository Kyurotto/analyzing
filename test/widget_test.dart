import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:logoguard/main.dart';

void main() {
  testWidgets('App shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const LogoGuardApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
  });
}
