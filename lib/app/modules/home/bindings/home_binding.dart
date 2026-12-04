import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

import '../../../data/local/game_cache.dart';
import '../../../data/local/hive_game_cache.dart';
import '../../../data/models/game.dart';
import '../../../core/network/dio_client.dart';
import '../../../data/remote/firestore_watchlist_repository.dart';
import '../../../data/remote/game_remote_data_source.dart';
import '../../../data/repository/game_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../core/services/auth_service.dart';
import '../controllers/home_controller.dart';
import '../../saved/controllers/saved_games_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    registerAuthService();
    Get.lazyPut<DioClient>(() => DioClient(), fenix: true);
    Get.lazyPut<GameRemoteDataSource>(
      () => GameRemoteDataSource(Get.find<DioClient>()),
      fenix: true,
    );
    if (!Get.isRegistered<GameCache>()) {
      Get.lazyPut<GameCache>(
        () => HiveGameCache(Get.find<Box<Game>>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<GameRepository>()) {
      Get.lazyPut<GameRepository>(
        () => GameRepository(
          Get.find<GameRemoteDataSource>(),
          cache: Get.find<GameCache>(),
        ),
        fenix: true,
      );
    }
    if (!Get.isRegistered<WatchlistRepository>()) {
      Get.lazyPut<WatchlistRepository>(
        () => FirestoreWatchlistRepository(authService: Get.find()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<SavedGamesController>()) {
      Get.put(
        SavedGamesController(repository: Get.find<WatchlistRepository>()),
        permanent: true,
      );
    }
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
