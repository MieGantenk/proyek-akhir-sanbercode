import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../controllers/register_controller.dart';

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    registerAuthService();
    Get.lazyPut<RegisterController>(
      () => RegisterController(authService: Get.find<AuthService>()),
    );
  }
}
