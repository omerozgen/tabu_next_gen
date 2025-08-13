import 'package:hive_flutter/hive_flutter.dart';
import '../../features/words/domain/word.dart';
// ignore_for_file: unused_import
import '../../features/settings/application/settings_providers.dart';
import '../../features/play/application/play_providers.dart';
import '../../features/team/domain/team.dart';

class HiveManager {
  static const String settingsBoxName = 'settings_box';
  static const String customWordsBoxName = 'custom_words_box';
  static const String metaBoxName = 'meta_box';
  static const String matchesBoxName = 'matches_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    // Register adapters
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TabuWordAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(GameSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(TeamAdapter());
    }

    await Hive.openBox<GameSettings>(settingsBoxName);
    await Hive.openBox<TabuWord>(customWordsBoxName);
    await Hive.openBox(metaBoxName);
    await Hive.openBox(matchesBoxName);
  }
}

class TabuWordAdapter extends TypeAdapter<TabuWord> {
  @override
  final int typeId = 1;

  @override
  TabuWord read(BinaryReader reader) {
    final main = reader.readString();
    final count = reader.readInt();
    final list = <String>[];
    for (int i = 0; i < count; i++) {
      list.add(reader.readString());
    }
    final hasCat = reader.readBool();
    final cat = hasCat ? reader.readString() : null;
    return TabuWord(mainWord: main, forbiddenWords: list, category: cat);
  }

  @override
  void write(BinaryWriter writer, TabuWord obj) {
    writer.writeString(obj.mainWord);
    writer.writeInt(obj.forbiddenWords.length);
    for (final s in obj.forbiddenWords) {
      writer.writeString(s);
    }
    writer.writeBool(obj.category != null);
    if (obj.category != null) writer.writeString(obj.category!);
  }
}

class GameSettingsAdapter extends TypeAdapter<GameSettings> {
  @override
  final int typeId = 2;

  @override
  GameSettings read(BinaryReader reader) {
    final roundSeconds = reader.readInt();
    final passLimit = reader.readInt();
    final tabooPenalty = reader.readInt();
    final totalRounds = reader.readInt();
    final sourceIndex = reader.readInt();
    return GameSettings(
      roundSeconds: roundSeconds,
      passLimit: passLimit,
      tabooPenalty: tabooPenalty,
      totalRounds: totalRounds,
      defaultWordSource: WordSource.values[sourceIndex],
    );
  }

  @override
  void write(BinaryWriter writer, GameSettings obj) {
    writer.writeInt(obj.roundSeconds);
    writer.writeInt(obj.passLimit);
    writer.writeInt(obj.tabooPenalty);
    writer.writeInt(obj.totalRounds);
    writer.writeInt(obj.defaultWordSource.index);
  }
}

class TeamAdapter extends TypeAdapter<Team> {
  @override
  final int typeId = 3;

  @override
  Team read(BinaryReader reader) {
    final name = reader.readString();
    final score = reader.readInt();
    final hasColor = reader.readBool();
    final color = hasColor ? reader.readInt() : null;
    return Team(name: name, score: score, color: color);
  }

  @override
  void write(BinaryWriter writer, Team obj) {
    writer.writeString(obj.name);
    writer.writeInt(obj.score);
    writer.writeBool(obj.color != null);
    if (obj.color != null) writer.writeInt(obj.color!);
  }
}
