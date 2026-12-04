import 'package:get/get.dart';

import '../../../data/remote/firestore_watchlist_repository.dart';
import '../../../data/repository/watchlist_repository.dart';
import '../../../core/services/auth_service.dart';
import '../controllers/saved_controller.dart';
import '../controllers/saved_games_controller.dart';

class SavedAccountBinding extends Bindings {
  @override
  void dependencies() {
    registerAuthService();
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
    Get.lazyPut<SavedAccountController>(() => SavedAccountController());
  }
}
