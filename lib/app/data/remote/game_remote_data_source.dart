import '../models/game.dart';
import '../../core/network/dio_client.dart';

class GameRemoteDataSource {
  const GameRemoteDataSource(this._dioClient);

  final DioClient _dioClient;

  Future<List<Game>> getGames({String? category}) async {
    final response = await _dioClient.get(
      '/games',
      queryParameters: category == null ? null : {'category': category},
    );
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Game API response was not a list.');
    }

    return data
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const FormatException('Game API returned an invalid item.');
          }
          return Game.fromJson(item);
        })
        .toList(growable: false);
  }

  Future<Game> getGameDetail(int id) async {
    final response = await _dioClient.get('/game', queryParameters: {'id': id});
    if (response.data is! Map<String, dynamic>) {
      throw const FormatException('Game detail response was not an object.');
    }
    return Game.fromJson(response.data as Map<String, dynamic>);
  }
}
