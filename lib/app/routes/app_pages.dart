import 'package:get/get.dart';

import '../core/middleware/auth_middleware.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/detail/bindings/detail_binding.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/saved/bindings/saved_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/detail/views/detail_view.dart';
import '../modules/saved/views/saved_view.dart';

part './app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.HOME;

  static final routes = [
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.DETAIL,
      page: () => const GameDetailView(),
      binding: DetailBinding(),
    ),
    GetPage(
      name: _Paths.SAVED,
      page: () => const SavedAccountView(),
      binding: SavedAccountBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
