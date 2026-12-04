import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

String? validateAuthEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Masukkan email';
  if (!GetUtils.isEmail(email)) return 'Masukkan format email yang valid';
  return null;
}

String? validateAuthPassword(String? value) {
  if (value == null || value.isEmpty) return 'Masukkan kata sandi';
  if (value.length < 6) return 'Kata sandi minimal 6 karakter';
  return null;
}

void showAuthError(
  FirebaseAuthException error, {
  required bool isRegistration,
}) {
  final message = switch (error.code) {
    'email-already-in-use' || 'credential-already-in-use' =>
      'Email ini sudah terdaftar. Silakan masuk atau gunakan email lain.',
    'wrong-password' ||
    'user-not-found' ||
    'invalid-credential' => 'Email atau kata sandi salah.',
    'weak-password' => 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.',
    'invalid-email' => 'Format email tidak valid.',
    'user-disabled' => 'Akun ini dinonaktifkan. Hubungi administrator.',
    'too-many-requests' => 'Terlalu banyak percobaan. Coba lagi beberapa saat.',
    'network-request-failed' =>
      'Koneksi internet bermasalah. Periksa jaringan Anda.',
    'operation-not-allowed' =>
      'Login email dan kata sandi belum diaktifkan di Firebase.',
    _ =>
      isRegistration
          ? 'Pendaftaran gagal. Periksa data Anda lalu coba lagi.'
          : 'Login gagal. Periksa email dan kata sandi lalu coba lagi.',
  };

  Get.snackbar(
    isRegistration ? 'Pendaftaran gagal' : 'Login gagal',
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: Get.theme.colorScheme.surface,
    colorText: Get.theme.colorScheme.onSurface,
    margin: const EdgeInsets.all(16),
  );
}
