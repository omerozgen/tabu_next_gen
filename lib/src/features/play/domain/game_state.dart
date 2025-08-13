import '../../words/domain/word.dart';
import 'word_play.dart';

class GameState {
  final bool isRunning;
  final bool isPaused;
  final int remainingSeconds;
  final int score;
  final int tabooCount;
  final int passCount;
  final int currentIndex;
  final List<TabuWord> words;
  final List<WordPlay> history;

  const GameState({
    required this.isRunning,
    required this.isPaused,
    required this.remainingSeconds,
    required this.score,
    required this.tabooCount,
    required this.passCount,
    required this.currentIndex,
    required this.words,
    required this.history,
  });

  TabuWord? get currentWord =>
      (currentIndex >= 0 && currentIndex < words.length)
      ? words[currentIndex]
      : null;

  GameState copyWith({
    bool? isRunning,
    bool? isPaused,
    int? remainingSeconds,
    int? score,
    int? tabooCount,
    int? passCount,
    int? currentIndex,
    List<TabuWord>? words,
    List<WordPlay>? history,
  }) {
    return GameState(
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      score: score ?? this.score,
      tabooCount: tabooCount ?? this.tabooCount,
      passCount: passCount ?? this.passCount,
      currentIndex: currentIndex ?? this.currentIndex,
      words: words ?? this.words,
      history: history ?? this.history,
    );
  }

  factory GameState.initial() => const GameState(
    isRunning: false,
    isPaused: false,
    remainingSeconds: 0,
    score: 0,
    tabooCount: 0,
    passCount: 0,
    currentIndex: 0,
    words: [],
    history: [],
  );
}
