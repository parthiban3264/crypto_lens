import 'package:flutter/material.dart';

import '../../views/login_screen.dart';
import '../../views/market_screen.dart';
import '../../views/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String market = '/market';

  static Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    market: (_) => const MarketScreen(),
  };
}
