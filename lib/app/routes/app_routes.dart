part of 'app_pages.dart';

// DO NOT EDIT. This is code generated via package:get_cli/get_cli.dart

abstract class Routes {
  Routes._();
  static const LOGIN = _Paths.LOGIN;
  static const REGISTER = _Paths.REGISTER;
  static const HOME = _Paths.HOME;
  static const SAVED = _Paths.SAVED;
  static const DETAIL = _Paths.DETAIL;
  static String detail(int id) => '/detail/$id';
}

abstract class _Paths {
  _Paths._();
  static const LOGIN = '/login';
  static const REGISTER = '/register';
  static const HOME = '/home';
  static const SAVED = '/saved';
  static const DETAIL = '/detail/:id';
}
