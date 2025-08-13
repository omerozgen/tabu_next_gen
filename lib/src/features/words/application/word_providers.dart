import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/word_repository.dart';
import '../domain/word.dart';

final wordRepositoryProvider = Provider<WordRepository>((ref) {
  return HiveWordRepository();
});

final allWordsProvider = FutureProvider<List<TabuWord>>((ref) async {
  final repo = ref.watch(wordRepositoryProvider);
  return repo.loadAllWords();
});

// Yalnızca kullanıcının kelimeleri
final customOnlyProvider = FutureProvider<List<TabuWord>>((ref) async {
  final repo = ref.watch(wordRepositoryProvider);
  return repo.loadCustomOnly();
});

final addWordProvider = FutureProvider.family<void, TabuWord>((
  ref,
  word,
) async {
  final repo = ref.watch(wordRepositoryProvider);
  await repo.addCustomWord(word);
  // refresh words
  ref.invalidate(allWordsProvider);
});
