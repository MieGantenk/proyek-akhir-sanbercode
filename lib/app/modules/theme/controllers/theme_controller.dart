import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  ThemeController({required SharedPreferences preferences})
    : _preferences = preferences,
      themeMode = _readThemeMode(preferences).obs;

  static const preferenceKey = 'theme_mode';

  final SharedPreferences _preferences;
  final Rx<ThemeMode> themeMode;
  bool _isPersisting = false;

  static ThemeMode _readThemeMode(SharedPreferences preferences) {
    return switch (preferences.getString(preferenceKey)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.dark,
    };
  }

  Future<void> toggleTheme() async {
    if (_isPersisting) return;
    _isPersisting = true;

    final nextMode = themeMode.value == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    Get.changeThemeMode(nextMode);
    themeMode.value = nextMode;

    try {
      final saved = await _preferences.setString(preferenceKey, nextMode.name);
      if (!saved) _showPersistenceError();
    } on PlatformException catch (error, stackTrace) {
      log(
        'Unable to persist the selected theme.',
        name: 'ThemeController',
        error: error,
        stackTrace: stackTrace,
      );
      _showPersistenceError();
    } finally {
      _isPersisting = false;
    }
  }

  void _showPersistenceError() {
    Get.snackbar(
      'Tema tidak tersimpan',
      'Pilihan tema berubah, tetapi gagal disimpan untuk sesi berikutnya.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
