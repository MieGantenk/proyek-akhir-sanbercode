import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:hive_ce/hive.dart';

import '../local/game_cache.dart';
import '../models/game.dart';
import '../remote/game_remote_data_source.dart';

class GameRepository {
  GameRepository(this._remoteDataSource, {this.cache});

  final GameRemoteDataSource _remoteDataSource;
  final GameCache? cache;

  Future<List<Game>> getGames({String? category}) async {
    try {
      final games = await _remoteDataSource.getGames(category: category);
      try {
        await cache?.writeGames(_cacheKey(category), games);
      } on HiveError catch (error, stackTrace) {
        log(
          'Unable to save the game catalog cache.',
          name: 'GameRepository',
          error: error,
          stackTrace: stackTrace,
        );
      }
      return games;
    } on DioException {
      final cachedGames = cache?.readGames(_cacheKey(category));
      if (cachedGames != null) return cachedGames;

      if (category != null) {
        final allGames = cache?.readGames(GameCache.allGamesKey);
        if (allGames != null) {
          return allGames
              .where(
                (game) =>
                    game.genre.toLowerCase().replaceAll(' ', '-') == category,
              )
              .toList(growable: false);
        }
      }
      rethrow;
    }
  }

  Future<Game> getGameDetail(int id) {
    return _remoteDataSource.getGameDetail(id);
  }

  String _cacheKey(String? category) => category == null
      ? GameCache.allGamesKey
      : GameCache.categoryKey(category);
}
