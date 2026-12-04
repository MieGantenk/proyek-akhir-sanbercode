import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game.dart';
import '../../theme/controllers/theme_controller.dart';
import '../../theme/views/theme_mode_button.dart';
import '../../../routes/app_pages.dart';
import '../../../core/theme/game_radar_palette.dart';
import '../controllers/home_controller.dart';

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

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeModeBuilder(
      builder: (context) => Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 20,
          title: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _surface,
                foregroundColor: _lime,
                child: Text(
                  controller.avatarInitial,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.isAuthenticated
                          ? 'Welcome back'
                          : 'Explore GameRadar',
                      style: TextStyle(
                        color: _secondaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Text(
                      controller.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            const ThemeModeButton(),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: IconButton.filled(
                tooltip: 'Tersimpan dan akun',
                onPressed: () => Get.toNamed(Routes.SAVED),
                style: IconButton.styleFrom(
                  backgroundColor: _surfaceRaised,
                  foregroundColor: _primaryText,
                ),
                icon: const Icon(Icons.bookmark_border_rounded),
              ),
            ),
          ],
        ),
        body: Obx(() {
          final filteredGames = controller.filteredGames;
          return RefreshIndicator(
            onRefresh: controller.retry,
            color: _lime,
            backgroundColor: _surface,
            child: CustomScrollView(
              controller: controller.scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _SearchAndCategories(controller: controller),
                ),
                if (controller.isLoading.value)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _LoadingState(),
                  )
                else if (controller.errorMessage.value != null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _ErrorState(
                      message: controller.errorMessage.value!,
                      onRetry: controller.retry,
                    ),
                  )
                else if (filteredGames.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(
                      searchQuery: controller.searchQuery.value,
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: _FeaturedSection(
                      game: filteredGames.first,
                      controller: controller,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _SectionHeading(
                      title: 'Discover Radar',
                      trailing: '${filteredGames.length} Titles',
                    ),
                  ),
                  if (filteredGames.length > 1)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 190,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.72,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final game = filteredGames[index + 1];
                          return _GameCard(game: game, controller: controller);
                        }, childCount: filteredGames.length - 1),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Text(
                          'More games will appear here as the catalog grows.',
                          style: TextStyle(color: _secondaryText, fontSize: 13),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          );
        }),
        bottomNavigationBar: _HomeNavigation(
          onDiscover: controller.scrollToTop,
          onSaved: () => Get.toNamed(Routes.SAVED),
        ),
      ),
    );
  }
}

class _SearchAndCategories extends StatelessWidget {
  const _SearchAndCategories({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 0, 24),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: TextField(
              key: const Key('game-search'),
              controller: controller.searchController,
              onChanged: controller.updateSearch,
              style: TextStyle(color: _primaryText, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search games, studios, or genres...',
                hintStyle: TextStyle(color: _secondaryText, fontSize: 14),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: _secondaryText,
                  size: 20,
                ),
                filled: true,
                fillColor: _surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide(color: _lime, width: 1),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: HomeController.categoryOptions.keys.map((category) {
                final selected = controller.selectedCategory.value == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) => controller.selectCategory(category),
                    showCheckmark: false,
                    backgroundColor: _surface,
                    selectedColor: _lime,
                    side: BorderSide(color: selected ? _lime : _border),
                    labelStyle: TextStyle(
                      color: selected ? _accentForeground : _secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    shape: const StadiumBorder(),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(color: _lime, strokeWidth: 3),
        ),
        SizedBox(height: 16),
        Text(
          'Loading the game catalog...',
          style: TextStyle(color: _secondaryText, fontSize: 13),
        ),
      ],
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, color: _secondaryText, size: 38),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: _secondaryText, fontSize: 14),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba Lagi'),
            style: FilledButton.styleFrom(
              backgroundColor: _lime,
              foregroundColor: _accentForeground,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.searchQuery});

  final String searchQuery;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.travel_explore_rounded, color: _secondaryText, size: 40),
          const SizedBox(height: 14),
          Text(
            searchQuery.isEmpty
                ? 'No games in this category yet.'
                : 'No games found for "$searchQuery".',
            textAlign: TextAlign.center,
            style: TextStyle(color: _secondaryText, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            'Try a different title, studio, or genre.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _secondaryText, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection({required this.game, required this.controller});

  final Game game;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeading(
            title: 'Featured Spotlight',
            trailing: 'FREE TO PLAY',
          ),
          InkWell(
            onTap: () => Get.toNamed(Routes.detail(game.id)),
            borderRadius: BorderRadius.circular(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 218,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _GameImage(url: game.thumbnail),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x08000000),
                            Color(0x28000000),
                            Color(0xE6000000),
                          ],
                          stops: [0, 0.35, 1],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: _Badge(
                        label: game.genre.toUpperCase(),
                        backgroundColor: _lime,
                        foregroundColor: _accentForeground,
                      ),
                    ),
                    Positioned(
                      right: 8,
                      top: 6,
                      child: _BookmarkButton(
                        game: game,
                        controller: controller,
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 18,
                      bottom: 17,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            game.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _primaryText,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${game.publisher} · ${game.platform}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: _primaryText, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: _primaryText,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          trailing,
          style: TextStyle(
            color: _lime,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ],
    ),
  );
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.game, required this.controller});

  final Game game;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Get.toNamed(Routes.detail(game.id)),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: _surface,
          border: Border.all(color: _border),
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _GameImage(url: game.thumbnail),
                  Positioned(
                    right: 5,
                    top: 5,
                    child: _BookmarkButton(
                      game: game,
                      controller: controller,
                      compact: true,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _primaryText,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${game.genre} · ${game.releaseYear}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _secondaryText, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameImage extends StatelessWidget {
  const _GameImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) => ColoredBox(
      color: _surfaceRaised,
      child: Center(
        child: Icon(
          Icons.videogame_asset_rounded,
          color: _secondaryText,
          size: 34,
        ),
      ),
    ),
  );
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({
    required this.game,
    required this.controller,
    this.compact = false,
  });

  final Game game;
  final HomeController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Lihat detail dan simpan ke akun',
      onPressed: () => Get.toNamed(Routes.detail(game.id)),
      style: IconButton.styleFrom(
        backgroundColor: _palette.overlay,
        foregroundColor: _primaryText,
        minimumSize: Size(compact ? 34 : 42, compact ? 34 : 42),
        fixedSize: Size(compact ? 34 : 42, compact ? 34 : 42),
        padding: EdgeInsets.zero,
      ),
      icon: Icon(Icons.bookmark_border_rounded, size: compact ? 17 : 20),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: foregroundColor,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
      ),
    ),
  );
}

class _HomeNavigation extends StatelessWidget {
  const _HomeNavigation({required this.onDiscover, required this.onSaved});

  final VoidCallback onDiscover;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) => SafeArea(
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
              child: FilledButton.icon(
                onPressed: onDiscover,
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: const Text('Discover'),
                style: FilledButton.styleFrom(
                  backgroundColor: _lime,
                  foregroundColor: _accentForeground,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: TextButton.icon(
                onPressed: onSaved,
                icon: const Icon(Icons.bookmark_border_rounded, size: 18),
                label: const Text('Saved'),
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
          ],
        ),
      ),
    ),
  );
}
