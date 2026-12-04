import 'package:get/get.dart';

import '../../../core/network/dio_client.dart';
import '../../../data/remote/firestore_watchlist_repository.dart';
import '../../../data/remote/game_remote_data_source.dart';
import '../../../data/repository/game_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../core/services/auth_service.dart';
import '../controllers/detail_controller.dart';
import '../../saved/controllers/saved_games_controller.dart';

class DetailBinding extends Bindings {
  @override
  void dependencies() {
    registerAuthService();
    if (!Get.isRegistered<DioClient>()) {
      Get.lazyPut<DioClient>(() => DioClient(), fenix: true);
    }
    if (!Get.isRegistered<GameRemoteDataSource>()) {
      Get.lazyPut<GameRemoteDataSource>(
        () => GameRemoteDataSource(Get.find<DioClient>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<GameRepository>()) {
      Get.lazyPut<GameRepository>(
        () => GameRepository(Get.find<GameRemoteDataSource>()),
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
    Get.lazyPut<GameDetailController>(() => GameDetailController());
  }
}
