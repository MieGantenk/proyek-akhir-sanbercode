import 'package:hive_ce/hive.dart';

import './game_cache.dart';
import '../models/game.dart';

class HiveGameCache implements GameCache {
  const HiveGameCache(this._box);

  static const boxName = 'home_games';

  final Box<Game> _box;

  @override
  List<Game>? readGames(String key) {
    final prefix = '$key:';
    final games = _box.keys
        .whereType<String>()
        .where((boxKey) => boxKey.startsWith(prefix))
        .map(_box.get)
        .whereType<Game>()
        .toList(growable: false);
    return games.isEmpty ? null : games;
  }

  @override
  Future<void> writeGames(String key, List<Game> games) async {
    final prefix = '$key:';
    final entries = {for (final game in games) '$prefix${game.id}': game};
    final oldKeys = _box.keys
        .whereType<String>()
        .where((boxKey) => boxKey.startsWith(prefix))
        .toList(growable: false);

    await _box.putAll(entries);
    await _box.deleteAll(
      oldKeys.where((boxKey) => !entries.containsKey(boxKey)).toList(),
    );
  }
}
