import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../data/models/game.dart';
import '../../../data/repository/watchlist_repository.dart';

class SavedGamesController extends GetxService {
  SavedGamesController({required WatchlistRepository repository})
    : _repository = repository;

  final WatchlistRepository _repository;
  final games = <Game>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();
  StreamSubscription<List<Game>>? _subscription;
  Completer<void>? _firstSnapshot;
  Object? _watchToken;

  bool isSaved(int gameId) => games.any((game) => game.id == gameId);

  Future<void> load() async {
    if (_subscription != null) {
      await _firstSnapshot?.future;
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;
    final firstSnapshot = Completer<void>();
    final watchToken = Object();
    _firstSnapshot = firstSnapshot;
    _watchToken = watchToken;
    try {
      _subscription = _repository.watchSavedGames().listen(
        (items) {
          if (!identical(_watchToken, watchToken)) return;
          games.assignAll(items);
          isLoading.value = false;
          errorMessage.value = null;
          if (!firstSnapshot.isCompleted) firstSnapshot.complete();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!identical(_watchToken, watchToken)) return;
          _handleWatchError(error, stackTrace);
          _subscription = null;
          _watchToken = null;
          if (!firstSnapshot.isCompleted) firstSnapshot.complete();
        },
      );
    } catch (error, stackTrace) {
      if (identical(_watchToken, watchToken)) {
        _handleWatchError(error, stackTrace);
        _subscription = null;
        _watchToken = null;
      }
      if (!firstSnapshot.isCompleted) firstSnapshot.complete();
    }
    await firstSnapshot.future;
  }

  void _handleWatchError(Object error, StackTrace stackTrace) {
    isLoading.value = false;
    errorMessage.value = switch (error) {
      FirebaseException() => 'Watchlist gagal dimuat. Coba lagi.',
      FormatException() => 'Data watchlist tidak valid.',
      _ => 'Watchlist gagal dimuat. Coba lagi.',
    };
    if (error is! FirebaseException && error is! FormatException) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
    }
  }

  void stopWatching() {
    final subscription = _subscription;
    _subscription = null;
    _watchToken = null;
    if (subscription != null) unawaited(subscription.cancel());
    final firstSnapshot = _firstSnapshot;
    if (firstSnapshot != null && !firstSnapshot.isCompleted) {
      firstSnapshot.complete();
    }
    _firstSnapshot = null;
    isLoading.value = false;
  }

  Future<void> save(Game game, String note) async {
    await _repository.saveGame(game, note);
    final savedGame = game.withPersonalNote(note);
    games.removeWhere((item) => item.id == game.id);
    games.insert(0, savedGame);
  }

  Future<void> remove(Game game) async {
    await _repository.removeGame(game.id);
    games.removeWhere((savedGame) => savedGame.id == game.id);
  }

  void clear() {
    games.clear();
    errorMessage.value = null;
  }

  @override
  void onClose() {
    stopWatching();
    super.onClose();
  }
}
