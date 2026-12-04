import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game.dart';
import '../../theme/controllers/theme_controller.dart';
import '../../theme/views/theme_mode_button.dart';
import '../../../routes/app_pages.dart';
import '../../../core/theme/game_radar_palette.dart';
import '../controllers/saved_controller.dart';

GameRadarPalette get _palette =>
    Get.find<ThemeController>().themeMode.value == ThemeMode.dark
    ? GameRadarPalette.dark
    : GameRadarPalette.light;
Color get _background => _palette.background;
Color get _surface => _palette.surface;
Color get _surfaceRaised => _palette.surfaceRaised;
Color get _border => _palette.border;
Color get _lime => _palette.accent;
Color get _accentForeground => _palette.accentForeground;
Color get _primaryText => _palette.primaryText;
Color get _secondaryText => _palette.secondaryText;

class SavedAccountView extends GetView<SavedAccountController> {
  const SavedAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeModeBuilder(
      builder: (context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          title: Text(
            'Saved & Account',
            style: TextStyle(
              color: _primaryText,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            const ThemeModeButton(),
            Obx(
              () => TextButton.icon(
                onPressed: controller.isSigningOut.value
                    ? null
                    : controller.signOut,
                icon: controller.isSigningOut.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _palette.error,
                        ),
                      )
                    : const Icon(Icons.logout_rounded, size: 16),
                label: Text('Logout'),
                style: TextButton.styleFrom(
                  foregroundColor: _palette.error,
                  backgroundColor: _palette.errorSurface,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Your saved games and player profile',
                style: TextStyle(color: _secondaryText, fontSize: 13),
              ),
              const SizedBox(height: 18),
              _AccountCard(controller: controller),
              const SizedBox(height: 28),
              Obx(() {
                final games = controller.savedGames.games.toList(
                  growable: false,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Saved Radar',
                            style: TextStyle(
                              color: _primaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${games.length} Saved',
                          style: TextStyle(color: _secondaryText, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (controller.savedGames.isLoading.value)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(color: _lime),
                        ),
                      )
                    else if (controller.savedGames.errorMessage.value != null)
                      _SavedErrorState(
                        message: controller.savedGames.errorMessage.value!,
                        onRetry: controller.savedGames.load,
                      )
                    else if (games.isEmpty)
                      const _EmptySavedState()
                    else
                      ...games.map(
                        (game) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SavedGameTile(
                            game: game,
                            onRemove: () => controller.removeGame(game),
                          ),
                        ),
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: Container(
              height: 58,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: _surfaceRaised,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton.icon(
                      onPressed: Get.back,
                      icon: const Icon(Icons.explore_rounded, size: 18),
                      label: const Text('Discover'),
                      style: TextButton.styleFrom(
                        foregroundColor: _secondaryText,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.bookmark_rounded, size: 18),
                      label: const Text('Saved'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _lime,
                        foregroundColor: _accentForeground,
                        disabledBackgroundColor: _lime,
                        disabledForegroundColor: _accentForeground,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.controller});

  final SavedAccountController controller;

  @override
  Widget build(BuildContext context) {
    final email = controller.currentUser?.email ?? 'No email available';
    final name = controller.displayName;
    final initial = name.isEmpty ? 'P' : name.substring(0, 1).toUpperCase();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 29,
            backgroundColor: _surfaceRaised,
            foregroundColor: _lime,
            child: Text(
              initial,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _secondaryText, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.circle, color: _lime, size: 8),
                    SizedBox(width: 6),
                    Text(
                      'FIREBASE ACCOUNT',
                      style: TextStyle(
                        color: _lime,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySavedState extends StatelessWidget {
  const _EmptySavedState();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
    decoration: BoxDecoration(
      color: _surface,
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Icon(Icons.bookmark_border_rounded, color: _secondaryText, size: 30),
        SizedBox(height: 10),
        Text(
          'No games saved yet',
          style: TextStyle(
            color: _primaryText,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Bookmark a game in Discover to keep it here.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _secondaryText, fontSize: 12),
        ),
      ],
    ),
  );
}

class _SavedGameTile extends StatelessWidget {
  const _SavedGameTile({required this.game, required this.onRemove});

  final Game game;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => Get.toNamed(Routes.detail(game.id)),
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Image.network(
                game.thumbnail,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => ColoredBox(
                  color: _surfaceRaised,
                  child: Icon(
                    Icons.videogame_asset_rounded,
                    color: _secondaryText,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  game.personalNote?.isNotEmpty == true
                      ? game.personalNote!
                      : '${game.genre} · ${game.releaseYear}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _secondaryText, fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus dari tersimpan',
            onPressed: onRemove,
            style: IconButton.styleFrom(
              backgroundColor: _surfaceRaised,
              foregroundColor: _secondaryText,
            ),
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
          ),
        ],
      ),
    ),
  );
}

class _SavedErrorState extends StatelessWidget {
  const _SavedErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: _secondaryText, fontSize: 13),
      ),
      TextButton(onPressed: onRetry, child: const Text('Coba Lagi')),
    ],
  );
}
