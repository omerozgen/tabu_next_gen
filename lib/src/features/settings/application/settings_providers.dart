import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
// ignore: unused_import
import '../../play/application/play_providers.dart';

// Oyun kelime kaynağı (artık UI'da kullanılmıyor, geriye dönük uyumluluk için tutuluyor)
enum WordSource { mixed, customOnly, builtInOnly }

class GameSettings {
  final int roundSeconds;
  final int passLimit;
  final int tabooPenalty;
  final int totalRounds;
  final WordSource defaultWordSource;
  const GameSettings({
    required this.roundSeconds,
    required this.passLimit,
    required this.tabooPenalty,
    required this.totalRounds,
    required this.defaultWordSource,
  });

  GameSettings copyWith({
    int? roundSeconds,
    int? passLimit,
    int? tabooPenalty,
    int? totalRounds,
    WordSource? defaultWordSource,
  }) => GameSettings(
    roundSeconds: roundSeconds ?? this.roundSeconds,
    passLimit: passLimit ?? this.passLimit,
    tabooPenalty: tabooPenalty ?? this.tabooPenalty,
    totalRounds: totalRounds ?? this.totalRounds,
    defaultWordSource: defaultWordSource ?? this.defaultWordSource,
  );
}

const String _settingsHiveBox = 'settings_box';
const String _settingsHiveKey = 'current';
const int _defaultRoundSeconds = 90;
const int _defaultPassLimit = 3;
const int _defaultTabooPenalty = 1; // tabu olunca 1 puan düş
const int _defaultTotalRounds = 4;
const WordSource _defaultWordSource = WordSource.mixed;

// MVVM isimlendirme: SettingsViewModel
final settingsViewModelProvider =
    NotifierProvider<SettingsViewModel, GameSettings>(SettingsViewModel.new);

// Geriye dönük alias
final gameSettingsProvider = settingsViewModelProvider;

class SettingsViewModel extends Notifier<GameSettings> {
  @override
  GameSettings build() {
    // Başlangıçta varsayılan, sonra async yükler ve update ederiz
    _loadFromHive();
    return const GameSettings(
      roundSeconds: _defaultRoundSeconds,
      passLimit: _defaultPassLimit,
      tabooPenalty: _defaultTabooPenalty,
      totalRounds: _defaultTotalRounds,
      defaultWordSource: _defaultWordSource,
    );
  }

  Future<void> _loadFromHive() async {
    final box = Hive.box<GameSettings>(_settingsHiveBox);
    final stored = box.get(_settingsHiveKey);
    if (stored != null) {
      state = stored;
    }
  }

  Future<void> setRoundSeconds(int seconds) async {
    state = state.copyWith(roundSeconds: seconds);
    _persist();
  }

  Future<void> setPassLimit(int value) async {
    state = state.copyWith(passLimit: value);
    _persist();
  }

  Future<void> setTabooPenalty(int value) async {
    state = state.copyWith(tabooPenalty: value);
    _persist();
  }

  Future<void> setTotalRounds(int value) async {
    state = state.copyWith(totalRounds: value);
    _persist();
  }

  Future<void> setDefaultWordSource(WordSource source) async {
    state = state.copyWith(defaultWordSource: source);
    _persist();
  }

  void _persist() {
    final box = Hive.box<GameSettings>(_settingsHiveBox);
    box.put(_settingsHiveKey, state);
  }
}
