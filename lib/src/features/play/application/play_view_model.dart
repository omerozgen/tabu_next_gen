import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/application/settings_view_model.dart';
import '../../words/application/word_providers.dart';
import '../../words/domain/word.dart';
import '../domain/game_state.dart';
import 'play_providers.dart';
import '../domain/word_play.dart';

final playViewModelProvider = NotifierProvider<PlayViewModel, GameState>(
  PlayViewModel.new,
);

class PlayViewModel extends Notifier<GameState> {
  Timer? _timer;

  // Özet istatistikler (MVVM: ViewModel üzerinden okunur)
  int get totalPlayed => state.history.length;
  int get correctCount =>
      state.history.where((e) => e.outcome == PlayOutcome.correct).length;
  int get tabooCountSummary =>
      state.history.where((e) => e.outcome == PlayOutcome.taboo).length;
  int get passCountSummary =>
      state.history.where((e) => e.outcome == PlayOutcome.pass).length;

  double get successRate => totalPlayed == 0 ? 0 : correctCount / totalPlayed;
  double get tabooRate =>
      totalPlayed == 0 ? 0 : tabooCountSummary / totalPlayed;
  double get passRate => totalPlayed == 0 ? 0 : passCountSummary / totalPlayed;

  @override
  GameState build() {
    ref.onDispose(() => _timer?.cancel());
    return GameState.initial();
  }

  Future<void> start() async {
    _timer?.cancel();
    final seconds = ref.read(gameSettingsProvider).roundSeconds;
    final repo = ref.read(wordRepositoryProvider);
    // Yeni mantık: Kaynak seçimi yok. Tüm built-in + özel kelimeler havuzda.
    List<TabuWord> words = await repo.loadAllWords();
    final selectedCats = ref.read(selectedCategoriesProvider);
    // customCategoryKey seçilmişse custom kelimeleri de dahil et
    final includeCustom = selectedCats.contains(customCategoryKey);
    final customOnly = await repo.loadCustomOnly();
    final customIds = customOnly.map((e) => e.id).toSet();
    final builtIn = words.where((w) => !customIds.contains(w.id)).toList();
    final baseAll = includeCustom ? [...builtIn, ...customOnly] : builtIn;
    final filteredByCat = selectedCats.isEmpty
        ? baseAll
        : baseAll.where((w) => selectedCats.contains(w.category)).toList();
    final basePool = filteredByCat.isEmpty ? words : filteredByCat;
    final recentlyUsed = repo.getRecentlyUsedWordIds();
    final fresh = basePool.where((w) => !recentlyUsed.contains(w.id)).toList();
    final pool = fresh.isNotEmpty
        ? fresh
        : basePool; // hepsi kullanıldıysa tüm havuz
    final shuffled = _shuffleWithReducedRepetition(pool);
    state = state.copyWith(
      isRunning: true,
      isPaused: false,
      remainingSeconds: seconds,
      score: 0,
      tabooCount: 0,
      passCount: 0,
      currentIndex: 0,
      words: shuffled,
      history: [],
    );

    _startTimer();
  }

  void end() {
    _timer?.cancel();
    // Kullanılmışları işaretle
    final used = state.words.take(state.currentIndex + 1);
    ref.read(wordRepositoryProvider).markUsedWords(used);
    state = state.copyWith(isRunning: false);
  }

  void pause() {
    if (!state.isRunning || state.isPaused) return;
    _timer?.cancel();
    state = state.copyWith(isPaused: true);
  }

  void resume() {
    if (!state.isRunning || !state.isPaused) return;
    state = state.copyWith(isPaused: false);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (state.isPaused) return;
      final next = state.remainingSeconds - 1;
      if (next <= 0) {
        end();
      } else {
        state = state.copyWith(remainingSeconds: next);
      }
    });
  }

  void _nextWord() {
    final nextIdx = state.currentIndex + 1;
    if (nextIdx >= state.words.length) {
      end();
    } else {
      state = state.copyWith(currentIndex: nextIdx);
    }
  }

  void markCorrect() {
    if (!state.isRunning) return;
    final current = state.currentWord;
    if (current != null) {
      final updatedHistory = [
        ...state.history,
        WordPlay(word: current, outcome: PlayOutcome.correct),
      ];
      state = state.copyWith(score: state.score + 1, history: updatedHistory);
    }
    _nextWord();
  }

  void markTaboo() {
    if (!state.isRunning) return;
    final penalty = ref.read(gameSettingsProvider).tabooPenalty;
    final newScore = state.score - penalty;
    final current = state.currentWord;
    if (current != null) {
      final updatedHistory = [
        ...state.history,
        WordPlay(word: current, outcome: PlayOutcome.taboo),
      ];
      state = state.copyWith(
        tabooCount: state.tabooCount + 1,
        score: newScore,
        history: updatedHistory,
      );
    } else {
      state = state.copyWith(tabooCount: state.tabooCount + 1, score: newScore);
    }
    _nextWord();
  }

  void pass() {
    if (!state.isRunning) return;
    final limit = ref.read(gameSettingsProvider).passLimit;
    if (state.passCount >= limit) return;
    final current = state.currentWord;
    if (current != null) {
      final updatedHistory = [
        ...state.history,
        WordPlay(word: current, outcome: PlayOutcome.pass),
      ];
      state = state.copyWith(
        passCount: state.passCount + 1,
        history: updatedHistory,
      );
    } else {
      state = state.copyWith(passCount: state.passCount + 1);
    }
    _nextWord();
  }
}

extension on PlayViewModel {
  List<TabuWord> _shuffleWithReducedRepetition(List<TabuWord> words) {
    final random = Random();
    final pool = [...words];
    pool.shuffle(random);

    const recentWindow = 10;
    final result = <TabuWord>[];
    while (pool.isNotEmpty) {
      final candidate = pool.removeAt(0);
      final recent = result.length <= recentWindow
          ? result
          : result.sublist(result.length - recentWindow);
      final tooSimilar = recent.any((w) {
        if (w.mainWord.toLowerCase() == candidate.mainWord.toLowerCase()) {
          return true;
        }
        final setA = w.forbiddenWords.map((e) => e.toLowerCase()).toSet();
        final setB = candidate.forbiddenWords
            .map((e) => e.toLowerCase())
            .toSet();
        final inter = setA.intersection(setB);
        return inter.length >= 3;
      });
      if (tooSimilar) {
        pool.add(candidate);
        if (pool.length < 3) {
          result.add(candidate);
        }
      } else {
        result.add(candidate);
      }
      if (result.length >= words.length) break;
    }
    if (result.isEmpty) {
      final copy = [...words];
      copy.shuffle(random);
      return copy;
    }
    return result;
  }
}
