import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game.dart';
import '../../../data/repository/game_repository.dart';
import '../../../core/middleware/auth_middleware.dart';
import '../../saved/controllers/saved_games_controller.dart';

class GameDetailController extends GetxController {
  GameDetailController({
    GameRepository? repository,
    SavedGamesController? savedGames,
  }) : _repository = repository ?? Get.find<GameRepository>(),
       savedGames = savedGames ?? Get.find<SavedGamesController>();

  final GameRepository _repository;
  final SavedGamesController savedGames;
  final game = Rxn<Game>();
  final isLoading = false.obs;
  final isPreparingSave = false.obs;
  final isSaving = false.obs;
  final errorMessage = RxnString();
  final noteController = TextEditingController();

  int? get gameId => int.tryParse(Get.parameters['id'] ?? '');

  @override
  void onInit() {
    super.onInit();
    loadGame();
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }

  Future<void> loadGame() async {
    final id = gameId;
    if (id == null || id <= 0) {
      errorMessage.value = 'ID game tidak valid.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _repository.getGameDetail(id);
      game.value = result;
      final savedCopy = savedGames.games.firstWhereOrNull(
        (savedGame) => savedGame.id == result.id,
      );
      noteController.text = savedCopy?.personalNote ?? '';
    } on DioException catch (error) {
      errorMessage.value = error.response?.statusCode == 404
          ? 'Game ini tidak ditemukan di katalog.'
          : 'Detail game gagal dimuat. Periksa koneksi lalu coba lagi.';
    } on FormatException {
      errorMessage.value = 'Data detail game tidak dapat dibaca.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> requestSave() async {
    final currentGame = game.value;
    if (currentGame == null ||
        isPreparingSave.value ||
        !AuthMiddleware.requireAuthentication('/detail/${currentGame.id}')) {
      return false;
    }

    isPreparingSave.value = true;
    try {
      await savedGames.load();
      if (savedGames.errorMessage.value != null) {
        Get.snackbar(
          'Watchlist tidak tersedia',
          'Catatan lama belum dimuat. Coba lagi agar tidak menimpa data.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.surface,
          colorText: Get.theme.colorScheme.onSurface,
          margin: const EdgeInsets.all(16),
        );
        return false;
      }

      final savedCopy = savedGames.games.firstWhereOrNull(
        (savedGame) => savedGame.id == currentGame.id,
      );
      noteController.text = savedCopy?.personalNote ?? '';
      return true;
    } finally {
      isPreparingSave.value = false;
    }
  }

  Future<bool> saveToAccount() async {
    final currentGame = game.value;
    if (currentGame == null ||
        !AuthMiddleware.requireAuthentication('/detail/${currentGame.id}')) {
      return false;
    }

    isSaving.value = true;
    try {
      await savedGames.save(currentGame, noteController.text);
      Get.back();
      Get.snackbar(
        'Tersimpan',
        'Game dan catatan pribadi sudah disimpan ke akun Anda.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.surface,
        colorText: Get.theme.colorScheme.onSurface,
        margin: const EdgeInsets.all(16),
      );
      return true;
    } on FirebaseException {
      Get.snackbar(
        'Gagal menyimpan',
        'Game belum tersimpan. Periksa koneksi dan izin Firestore.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.surface,
        colorText: Get.theme.colorScheme.onSurface,
        margin: const EdgeInsets.all(16),
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
