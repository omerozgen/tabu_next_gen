import '../../words/domain/word.dart';

enum PlayOutcome { correct, taboo, pass }

class WordPlay {
  final TabuWord word;
  final PlayOutcome outcome;

  const WordPlay({required this.word, required this.outcome});
}
