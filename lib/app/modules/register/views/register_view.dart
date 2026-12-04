import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/auth_views.dart';
import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) =>
      AuthPage(isRegister: true, form: RegisterForm(controller: controller));
}
