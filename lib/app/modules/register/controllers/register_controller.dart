import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/middleware/auth_middleware.dart';
import '../../../core/services/auth_form_helpers.dart';
import '../../../core/services/auth_service.dart';
import '../../../routes/app_pages.dart';

class RegisterController extends GetxController {
  RegisterController({AuthService? authService})
    : _authService = authService ?? Get.find<AuthService>();

  final AuthService _authService;
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final isPasswordVisible = false.obs;
  final isConfirmPasswordVisible = false.obs;
  final isLoading = false.obs;

  String? validateEmail(String? value) => validateAuthEmail(value);

  String? validatePassword(String? value) => validateAuthPassword(value);

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Konfirmasi kata sandi';
    if (value != passwordController.text) {
      return 'Konfirmasi kata sandi tidak cocok';
    }
    return null;
  }

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.toggle();

  Future<void> register() async {
    if (isLoading.value || formKey.currentState?.validate() != true) return;

    isLoading.value = true;
    try {
      final name = nameController.text.trim();
      await _authService.register(
        email: emailController.text.trim(),
        password: passwordController.text,
        displayName: name.isEmpty ? null : name,
      );
      Get.offAllNamed(AuthMiddleware.takePendingRoute() ?? Routes.HOME);
    } on FirebaseAuthException catch (error) {
      showAuthError(error, isRegistration: true);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
