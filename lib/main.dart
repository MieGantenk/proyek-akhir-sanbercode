import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import './app/data/local/hive_game_cache.dart';
import './app/data/models/game.dart';
import './app/modules/theme/controllers/theme_controller.dart';
import './app/routes/app_pages.dart';
import './app/core/theme/app_theme.dart';
import './firebase_options.dart';
import './hive_registrar.g.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  Hive.registerAdapters();
  final gameBox = await Hive.openBox<Game>(HiveGameCache.boxName);
  Get.put<Box<Game>>(gameBox, permanent: true);
  final preferences = await SharedPreferences.getInstance();
  final themeController = ThemeController(preferences: preferences);
  Get.put<ThemeController>(themeController, permanent: true);
  runApp(
    GetMaterialApp(
      title: "GameRadar",
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeController.themeMode.value,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}
