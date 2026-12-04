import '../models/game.dart';

abstract class WatchlistRepository {
  Stream<List<Game>> watchSavedGames();

  Future<void> saveGame(Game game, String note);

  Future<void> removeGame(int gameId);
}
