import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/theme_controller.dart';

class ThemeModeBuilder extends StatelessWidget {
  const ThemeModeBuilder({super.key, required this.builder});

  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Obx(() {
    Get.find<ThemeController>().themeMode.value;
    return builder(context);
  });
}

class ThemeModeButton extends GetView<ThemeController> {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final isDark = controller.themeMode.value == ThemeMode.dark;
    return IconButton(
      tooltip: isDark ? 'Ganti ke tema terang' : 'Ganti ke tema gelap',
      onPressed: controller.toggleTheme,
      icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
    );
  });
}
