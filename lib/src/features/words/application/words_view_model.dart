import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'word_providers.dart';
import '../domain/word.dart';

final wordsViewModelProvider = Provider<WordsViewModel>((ref) {
  return WordsViewModel(ref);
});

class WordsViewModel {
  final Ref ref;
  WordsViewModel(this.ref);

  AsyncValue<List<TabuWord>> watchCustomOnly() => ref.watch(customOnlyProvider);

  Future<void> add(TabuWord word) async {
    await ref.read(addWordProvider(word).future);
    // Ekleme sonrası JSON'a da dışa aktar (otomatik yedek)
    final repo = ref.read(wordRepositoryProvider);
    await repo.exportCustomWords();
  }

  Future<void> clearRecentHistory() async {
    final repo = ref.read(wordRepositoryProvider);
    await repo.clearUsedHistory();
    ref.invalidate(allWordsProvider);
  }
}
