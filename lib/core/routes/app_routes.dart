import 'package:flutter/material.dart';

import '../../data/models/request_category.dart';
import '../../presentation/screens/category_request/category_request_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/login/login_screen.dart';
import '../../presentation/screens/requests/requests_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const login = '/';
  static const home = '/home';
  static const categoryRequest = '/solicitar';
  static const requests = '/solicitacoes';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
      case categoryRequest:
        final category = settings.arguments as RequestCategory;
        return MaterialPageRoute<String>(
          builder: (_) => CategoryRequestScreen(category: category),
          settings: settings,
        );
      case requests:
        return MaterialPageRoute<void>(
          builder: (_) => const RequestsScreen(),
          settings: settings,
        );
      case login:
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
    }
  }
}
