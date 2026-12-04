import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/game.dart';
import '../../theme/controllers/theme_controller.dart';
import '../../theme/views/theme_mode_button.dart';
import '../../../core/theme/game_radar_palette.dart';
import '../controllers/detail_controller.dart';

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

class GameDetailView extends GetView<GameDetailController> {
  const GameDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeModeBuilder(
      builder: (context) => Scaffold(
        backgroundColor: _background,
        body: Obx(() {
          if (controller.isLoading.value) {
            return Center(child: CircularProgressIndicator(color: _lime));
          }
          final game = controller.game.value;
          if (game == null) {
            return _DetailError(
              message: controller.errorMessage.value ?? 'Game tidak ditemukan.',
              onRetry: controller.loadGame,
            );
          }
          return _DetailContent(game: game, controller: controller);
        }),
        bottomNavigationBar: Obx(() {
          final game = controller.game.value;
          if (game == null) return const SizedBox.shrink();
          return _DetailActionBar(controller: controller);
        }),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.game, required this.controller});

  final Game game;
  final GameDetailController controller;

  @override
  Widget build(BuildContext context) {
    final gallery = game.screenshots.isEmpty
        ? [game.thumbnail]
        : game.screenshots;
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          expandedHeight: 255,
          pinned: true,
          leading: _CircleAction(
            icon: Icons.arrow_back_rounded,
            label: 'Kembali',
            onPressed: Get.back,
          ),
          actions: [
            const ThemeModeButton(),
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: _CircleAction(
                icon: Icons.bookmark_border_rounded,
                label: 'Simpan ke akun',
                onPressed: () => _showSaveDialog(controller),
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  game.thumbnail,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: _surface,
                    child: Icon(
                      Icons.videogame_asset_rounded,
                      color: _secondaryText,
                      size: 52,
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x55000000), Color(0xF20B0E0F)],
                      stops: [0.2, 1],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          sliver: SliverList.list(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      game.title,
                      style: TextStyle(
                        color: _primaryText,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const _FreeBadge(),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                game.developer,
                style: TextStyle(color: _secondaryText, fontSize: 14),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _InfoChip(label: game.genre, accent: true),
                  _InfoChip(label: game.releaseYear),
                  _InfoChip(label: game.platform),
                ],
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Gallery'),
              const SizedBox(height: 12),
              SizedBox(
                height: 138,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: gallery.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 240,
                      child: Image.network(
                        gallery[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            ColoredBox(
                              color: _surface,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: _secondaryText,
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Overview'),
              const SizedBox(height: 10),
              Text(
                game.description?.trim().isNotEmpty == true
                    ? game.description!
                    : game.shortDescription,
                style: TextStyle(
                  color: _secondaryText,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              if (game.minimumSystemRequirements.isNotEmpty) ...[
                const SizedBox(height: 24),
                const _SectionTitle('Minimum Requirements'),
                const SizedBox(height: 10),
                ...game.minimumSystemRequirements.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          color: _secondaryText,
                          fontSize: 13,
                          height: 1.45,
                        ),
                        children: [
                          TextSpan(
                            text: '${_requirementLabel(entry.key)}: ',
                            style: TextStyle(
                              color: _primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          TextSpan(text: entry.value),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailActionBar extends StatelessWidget {
  const _DetailActionBar({required this.controller});

  final GameDetailController controller;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      decoration: BoxDecoration(
        color: _background,
        border: Border(top: BorderSide(color: _border)),
      ),
      child: Row(
        children: [
          _CircleAction(
            icon: Icons.arrow_back_rounded,
            label: 'Kembali',
            onPressed: Get.back,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: () => _showSaveDialog(controller),
                icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                label: const Text('Save to Account'),
                style: FilledButton.styleFrom(
                  backgroundColor: _lime,
                  foregroundColor: _accentForeground,
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SaveNoteDialog extends StatelessWidget {
  const _SaveNoteDialog({required this.controller});

  final GameDetailController controller;

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: _surface,
    title: Text(
      'Personal Radar Note',
      style: TextStyle(color: _primaryText, fontWeight: FontWeight.w700),
    ),
    content: TextField(
      key: const Key('personal-radar-note'),
      controller: controller.noteController,
      minLines: 2,
      maxLines: 4,
      maxLength: 300,
      style: TextStyle(color: _primaryText),
      decoration: InputDecoration(
        hintText: 'e.g. Day-one pickup for co-op campaign',
        hintStyle: TextStyle(color: _secondaryText, fontSize: 13),
        filled: true,
        fillColor: _background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: _lime),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: Get.back,
        child: Text('Batal', style: TextStyle(color: _secondaryText)),
      ),
      Obx(
        () => FilledButton(
          onPressed: controller.isSaving.value
              ? null
              : controller.saveToAccount,
          style: FilledButton.styleFrom(
            backgroundColor: _lime,
            foregroundColor: _accentForeground,
            disabledBackgroundColor: _lime,
            disabledForegroundColor: _accentForeground,
          ),
          child: controller.isSaving.value
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _accentForeground,
                  ),
                )
              : const Text('Save to Account'),
        ),
      ),
    ],
  );
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Kembali',
              onPressed: Get.back,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: _secondaryText),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: _lime,
                foregroundColor: _accentForeground,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: TextStyle(
      color: _primaryText,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
  );
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, this.accent = false});

  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: accent ? _palette.accentSurface : _surface,
      border: Border.all(color: accent ? _palette.accentBorder : _border),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: accent ? _lime : _secondaryText,
        fontSize: 11,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}

class _FreeBadge extends StatelessWidget {
  const _FreeBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: _surfaceRaised,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Icon(Icons.circle, size: 7, color: _lime),
        const SizedBox(width: 6),
        Text(
          'FREE',
          style: TextStyle(
            color: _primaryText,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: _palette.overlay,
      foregroundColor: _primaryText,
      fixedSize: const Size(44, 44),
    ),
    icon: Icon(icon, size: 20),
  );
}

Future<void> _showSaveDialog(GameDetailController controller) async {
  if (!await controller.requestSave()) return;
  Get.dialog(
    _SaveNoteDialog(controller: controller),
    barrierDismissible: false,
  );
}

String _requirementLabel(String key) {
  return switch (key) {
    'os' => 'OS',
    'processor' => 'Processor',
    'memory' => 'Memory',
    'graphics' => 'Graphics',
    'storage' => 'Storage',
    _ => key,
  };
}
