import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';

class AuthMiddleware extends GetMiddleware {
  static String? _pendingRoute;

  @override
  RouteSettings? redirect(String? route) {
    if (Get.find<AuthService>().isAuthenticated) return null;
    _pendingRoute = route;
    return const RouteSettings(name: '/login');
  }

  static bool requireAuthentication(String route) {
    if (Get.find<AuthService>().isAuthenticated) return true;
    _pendingRoute = route;
    Get.offAllNamed('/login');
    return false;
  }

  static String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }
}
