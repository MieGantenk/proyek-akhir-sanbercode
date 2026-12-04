import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../controllers/login_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    registerAuthService();
    Get.lazyPut<LoginController>(
      () => LoginController(authService: Get.find<AuthService>()),
    );
  }
}
