import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

import '../../../data/models/game.dart';
import '../../../data/repository/game_repository.dart';
import '../../../core/services/auth_service.dart';
import '../../saved/controllers/saved_games_controller.dart';

class HomeController extends GetxController {
  HomeController({
    GameRepository? repository,
    AuthService? authService,
    SavedGamesController? savedGames,
  }) : _repository = repository ?? Get.find<GameRepository>(),
       _authService = authService ?? Get.find<AuthService>(),
       savedGames = savedGames ?? Get.find<SavedGamesController>();

  static const categoryOptions = <String, String?>{
    'All Games': null,
    'Shooter': 'shooter',
    'Sci-Fi': 'sci-fi',
    'Action RPG': 'action-rpg',
    'Racing': 'racing',
  };

  final GameRepository _repository;
  final AuthService _authService;
  final SavedGamesController savedGames;
  final searchController = TextEditingController();
  final scrollController = ScrollController();
  final games = <Game>[].obs;
  final searchQuery = ''.obs;
  final selectedCategory = 'All Games'.obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  int _requestId = 0;

  String get displayName {
    final user = _authService.currentUser;
    final displayName = user?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final email = user?.email;
    if (email != null && email.contains('@')) return email.split('@').first;
    return 'Player';
  }

  bool get isAuthenticated => _authService.isAuthenticated;

  String get avatarInitial =>
      displayName.isEmpty ? 'P' : displayName.substring(0, 1).toUpperCase();

  List<Game> get filteredGames {
    final query = searchQuery.value.trim().toLowerCase();
    final loadedGames = games.toList(growable: false);
    if (query.isEmpty) return loadedGames;
    return loadedGames
        .where((game) {
          return [
            game.title,
            game.genre,
            game.platform,
            game.publisher,
            game.developer,
            game.shortDescription,
          ].any((value) => value.toLowerCase().contains(query));
        })
        .toList(growable: false);
  }

  @override
  void onInit() {
    super.onInit();
    loadGames();
  }

  @override
  void onClose() {
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  void scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  Future<void> selectCategory(String label) async {
    if (!categoryOptions.containsKey(label)) return;
    selectedCategory.value = label;
    await loadGames(category: categoryOptions[label]);
  }

  Future<void> retry() {
    return loadGames(category: categoryOptions[selectedCategory.value]);
  }

  Future<void> loadGames({String? category}) async {
    final requestId = ++_requestId;
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await _repository.getGames(category: category);
      if (requestId == _requestId) games.assignAll(result);
    } on DioException catch (error) {
      if (requestId == _requestId) {
        errorMessage.value = _networkErrorMessage(error);
      }
    } on FormatException {
      if (requestId == _requestId) {
        errorMessage.value =
            'Data katalog tidak dapat dibaca. Silakan coba lagi.';
      }
    } on HiveError {
      if (requestId == _requestId) {
        errorMessage.value = 'Cache katalog gagal dibaca. Silakan coba lagi.';
      }
    } finally {
      if (requestId == _requestId) isLoading.value = false;
    }
  }

  String _networkErrorMessage(DioException error) {
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return 'Tidak dapat terhubung ke katalog game. Periksa koneksi internet.';
    }
    final statusCode = error.response?.statusCode;
    if (statusCode != null) {
      return 'Katalog game merespons dengan error ($statusCode). Coba lagi.';
    }
    return 'Katalog game gagal dimuat. Coba lagi beberapa saat.';
  }
}
