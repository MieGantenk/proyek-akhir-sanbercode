import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/middleware/auth_middleware.dart';
import '../../../core/services/auth_form_helpers.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class LoginController extends GetxController {
  LoginController({AuthService? authService})
    : _authService = authService ?? Get.find<AuthService>();

  final AuthService _authService;
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final isPasswordVisible = false.obs;
  final isLoading = false.obs;

  String? validateEmail(String? value) => validateAuthEmail(value);

  String? validatePassword(String? value) => validateAuthPassword(value);

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  Future<void> login() async {
    if (isLoading.value || formKey.currentState?.validate() != true) return;

    isLoading.value = true;
    try {
      await _authService.signIn(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.offAllNamed(AuthMiddleware.takePendingRoute() ?? Routes.HOME);
    } on FirebaseAuthException catch (error) {
      showAuthError(error, isRegistration: false);
    } finally {
      isLoading.value = false;
    }
  }

  void showPasswordRecoveryMessage() {
    Get.snackbar(
      'Pemulihan kata sandi',
      'Fitur pemulihan kata sandi belum tersedia.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Get.theme.colorScheme.surface,
      colorText: Get.theme.colorScheme.onSurface,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
