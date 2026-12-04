import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game.dart';
import '../../../routes/app_pages.dart';
import '../../../core/services/auth_service.dart';
import './saved_games_controller.dart';

class SavedAccountController extends GetxController {
  SavedAccountController({
    AuthService? authService,
    SavedGamesController? savedGames,
  }) : _authService = authService ?? Get.find<AuthService>(),
       savedGames = savedGames ?? Get.find<SavedGamesController>();

  final AuthService _authService;
  final SavedGamesController savedGames;
  final isSigningOut = false.obs;

  User? get currentUser => _authService.currentUser;

  @override
  void onInit() {
    super.onInit();
    savedGames.load();
  }

  String get displayName {
    final name = currentUser?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = currentUser?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Player';
  }

  Future<void> signOut() async {
    if (isSigningOut.value) return;
    isSigningOut.value = true;
    try {
      savedGames.stopWatching();
      await AuthService.to.logout();
      savedGames.clear();
      Get.offAllNamed(Routes.LOGIN);
    } on FirebaseAuthException {
      await savedGames.load();
      Get.snackbar(
        'Tidak dapat keluar',
        'Terjadi kendala saat keluar dari akun. Coba lagi.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.surface,
        colorText: Get.theme.colorScheme.onSurface,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      isSigningOut.value = false;
    }
  }

  Future<void> removeGame(Game game) async {
    try {
      await savedGames.remove(game);
    } on FirebaseException {
      Get.snackbar(
        'Gagal menghapus',
        'Game belum dapat dihapus dari watchlist.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.surface,
        colorText: Get.theme.colorScheme.onSurface,
        margin: const EdgeInsets.all(16),
      );
    }
  }
}
