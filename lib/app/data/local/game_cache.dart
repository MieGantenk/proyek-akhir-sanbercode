import '../models/game.dart';

abstract interface class GameCache {
  static const allGamesKey = 'all';

  static String categoryKey(String category) => 'category:$category';

  List<Game>? readGames(String key);

  Future<void> writeGames(String key, List<Game> games);
}
