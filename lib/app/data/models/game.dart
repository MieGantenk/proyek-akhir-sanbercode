import 'package:hive_ce/hive.dart';

part './game.g.dart';

@HiveType(typeId: 1)
class Game {
  const Game({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    this.description,
    this.gameUrl,
    this.screenshots = const [],
    this.minimumSystemRequirements = const {},
    this.personalNote,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    String requiredString(String key) {
      final value = json[key];
      if (value is! String || value.isEmpty) {
        throw FormatException('Missing or invalid "$key" in game response.');
      }
      return value;
    }

    final id = json['id'];
    if (id is! int) {
      throw const FormatException('Missing or invalid game id.');
    }

    final requirements = json['minimum_system_requirements'];
    final screenshots = json['screenshots'];
    return Game(
      id: id,
      title: requiredString('title'),
      thumbnail: requiredString('thumbnail'),
      shortDescription: requiredString('short_description'),
      genre: requiredString('genre'),
      platform: requiredString('platform'),
      publisher: requiredString('publisher'),
      developer: requiredString('developer'),
      releaseDate: requiredString('release_date'),
      description: json['description'] is String
          ? json['description'] as String
          : null,
      gameUrl: json['game_url'] is String ? json['game_url'] as String : null,
      screenshots: screenshots is List
          ? screenshots
                .whereType<Map<String, dynamic>>()
                .map((screenshot) => screenshot['image'])
                .whereType<String>()
                .toList(growable: false)
          : const [],
      minimumSystemRequirements: requirements is Map<String, dynamic>
          ? requirements.map((key, value) => MapEntry(key, value.toString()))
          : const {},
      personalNote: json['personalNote'] is String
          ? json['personalNote'] as String
          : null,
    );
  }

  @HiveField(0)
  final int id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final String thumbnail;
  @HiveField(3)
  final String shortDescription;
  @HiveField(4)
  final String genre;
  @HiveField(5)
  final String platform;
  @HiveField(6)
  final String publisher;
  @HiveField(7)
  final String developer;
  @HiveField(8)
  final String releaseDate;
  @HiveField(9)
  final String? description;
  @HiveField(10)
  final String? gameUrl;
  @HiveField(11)
  final List<String> screenshots;
  @HiveField(12)
  final Map<String, String> minimumSystemRequirements;
  @HiveField(13)
  final String? personalNote;

  String get releaseYear =>
      releaseDate.length >= 4 ? releaseDate.substring(0, 4) : releaseDate;

  Game withPersonalNote(String note) => Game(
    id: id,
    title: title,
    thumbnail: thumbnail,
    shortDescription: shortDescription,
    genre: genre,
    platform: platform,
    publisher: publisher,
    developer: developer,
    releaseDate: releaseDate,
    description: description,
    gameUrl: gameUrl,
    screenshots: screenshots,
    minimumSystemRequirements: minimumSystemRequirements,
    personalNote: note,
  );
}
