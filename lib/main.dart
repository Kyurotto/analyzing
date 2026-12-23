import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app_state.dart';
import 'app/theme.dart';
import 'screens/auth.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/home.dart';
import 'screens/logo.dart';
import 'screens/product.dart';
import 'screens/history_profile.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Keep semantics enabled for web/e2e accessibility tree.
  SemanticsBinding.instance.ensureSemantics();
  runApp(const LogoGuardApp());
}

class LogoGuardApp extends StatefulWidget {
  const LogoGuardApp({super.key});
  @override
  State<LogoGuardApp> createState() => _LogoGuardAppState();
}

class _LogoGuardAppState extends State<LogoGuardApp> {
  final AppState _state = AppState();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'LogoGuard',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        onGenerateRoute: (settings) {
          final args = settings.arguments;
          Widget page = switch (settings.name) {
            '/' => const SplashScreen(),
            '/login' => const LoginScreen(),
            '/register' => const RegisterScreen(),
            '/home' => const HomeScreen(),
            '/logo-scan' => const LogoScanScreen(),
            '/logo-camera' => const LogoCameraScreen(),
            '/logo-loading' => LogoLoadingScreen(imageName: args as String?),
            '/logo-result' => LogoResultScreen(record: args as ScanRecord),
            '/product-scan' => const ProductScanScreen(),
            '/product-camera' => ProductCameraScreen(category: (args as String?) ?? 'Shoes'),
            '/product-loading' => ProductLoadingScreen(args: args as Map<String, dynamic>),
            '/product-result' => ProductResultScreen(record: args as ScanRecord),
            '/price-compare' => PriceCompareScreen(record: args as ScanRecord),
            '/history' => const HistoryScreen(),
            '/profile' => const ProfileScreen(),
            '/admin' => const AdminRoot(),
            _ => const SplashScreen(),
          };
          return MaterialPageRoute(builder: (_) => page, settings: settings);
        },
      ),
    );
  }
}
