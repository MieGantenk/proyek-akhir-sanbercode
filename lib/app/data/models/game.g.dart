// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GameAdapter extends TypeAdapter<Game> {
  @override
  final typeId = 1;

  @override
  Game read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Game(
      id: (fields[0] as num).toInt(),
      title: fields[1] as String,
      thumbnail: fields[2] as String,
      shortDescription: fields[3] as String,
      genre: fields[4] as String,
      platform: fields[5] as String,
      publisher: fields[6] as String,
      developer: fields[7] as String,
      releaseDate: fields[8] as String,
      description: fields[9] as String?,
      gameUrl: fields[10] as String?,
      screenshots: fields[11] == null
          ? const []
          : (fields[11] as List).cast<String>(),
      minimumSystemRequirements: fields[12] == null
          ? const {}
          : (fields[12] as Map).cast<String, String>(),
      personalNote: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Game obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.thumbnail)
      ..writeByte(3)
      ..write(obj.shortDescription)
      ..writeByte(4)
      ..write(obj.genre)
      ..writeByte(5)
      ..write(obj.platform)
      ..writeByte(6)
      ..write(obj.publisher)
      ..writeByte(7)
      ..write(obj.developer)
      ..writeByte(8)
      ..write(obj.releaseDate)
      ..writeByte(9)
      ..write(obj.description)
      ..writeByte(10)
      ..write(obj.gameUrl)
      ..writeByte(11)
      ..write(obj.screenshots)
      ..writeByte(12)
      ..write(obj.minimumSystemRequirements)
      ..writeByte(13)
      ..write(obj.personalNote);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
