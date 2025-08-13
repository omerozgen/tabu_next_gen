import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:hive/hive.dart';
import '../domain/word.dart';

abstract class WordRepository {
  Future<List<TabuWord>> loadAllWords();
  Future<void> addCustomWord(TabuWord word);
  Future<void> markUsedWords(Iterable<TabuWord> words);
  Set<String> getRecentlyUsedWordIds();
  Future<void> clearUsedHistory();
  Future<File> exportCustomWords();
  Future<void> importCustomWords(File file);
  Future<List<TabuWord>> loadCustomOnly();
}

class HiveWordRepository implements WordRepository {
  static const String _customBox = 'custom_words_box';
  static const String _metaBox = 'meta_box';
  static const String _usedKey = 'used_word_ids_v1';

  @override
  Future<List<TabuWord>> loadAllWords() async {
    final builtIn = await _loadBuiltInWords();
    final custom = _loadCustomWords();
    return [...builtIn, ...custom];
  }

  @override
  Future<void> addCustomWord(TabuWord word) async {
    final box = Hive.box<TabuWord>(_customBox);
    await box.add(word);
  }

  @override
  Future<File> exportCustomWords() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/my_tabu_words.json');
    final data = _loadCustomWords().map((e) => e.toMap()).toList();
    await file.writeAsString(jsonEncode(data));
    return file;
  }

  @override
  Future<void> importCustomWords(File file) async {
    if (!await file.exists()) return;
    try {
      final content = await file.readAsString();
      final list = (jsonDecode(content) as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(TabuWord.fromMap)
          .toList();
      final box = Hive.box<TabuWord>(_customBox);
      await box.clear();
      for (final w in list) {
        await box.add(w);
      }
    } catch (_) {
      // ignore invalid file
    }
  }

  @override
  Future<List<TabuWord>> loadCustomOnly() async {
    return _loadCustomWords();
  }

  @override
  Future<void> markUsedWords(Iterable<TabuWord> words) async {
    final meta = Hive.box(_metaBox);
    final current =
        (meta.get(_usedKey) as List?)?.cast<String>().toList() ?? <String>[];
    final updated = {...current, ...words.map((w) => w.id)}.toList();
    if (updated.length > 200) {
      updated.removeRange(0, updated.length - 200);
    }
    await meta.put(_usedKey, updated);
  }

  @override
  Set<String> getRecentlyUsedWordIds() {
    final meta = Hive.box(_metaBox);
    final list = (meta.get(_usedKey) as List?)?.cast<String>();
    return list == null ? <String>{} : list.toSet();
  }

  @override
  Future<void> clearUsedHistory() async {
    final meta = Hive.box(_metaBox);
    await meta.delete(_usedKey);
  }

  List<TabuWord> _loadCustomWords() {
    final box = Hive.box<TabuWord>(_customBox);
    return box.values.toList(growable: false);
  }

  Future<List<TabuWord>> _loadBuiltInWords() async {
    // Çoklu dosya: AssetManifest'ten `assets/words/*.json` topla
    final manifestStr = await rootBundle.loadString('AssetManifest.json');
    final manifest = jsonDecode(manifestStr) as Map<String, dynamic>;
    final files = manifest.keys
        .where((k) => k.startsWith('assets/words/') && k.endsWith('.json'))
        .toList();
    if (files.isEmpty) {
      // Geriye dönük: tek dosyayı dene
      final jsonStr = await rootBundle.loadString('assets/words/tr_words.json');
      final data = jsonDecode(jsonStr) as List<dynamic>;
      return data.cast<Map<String, dynamic>>().map(TabuWord.fromMap).toList();
    }
    final result = <TabuWord>[];
    for (final f in files) {
      final jsonStr = await rootBundle.loadString(f);
      final data = jsonDecode(jsonStr) as List<dynamic>;
      final cat = _categoryFromPath(f);
      result.addAll(
        data
            .cast<Map<String, dynamic>>()
            .map(TabuWord.fromMap)
            .map((w) => w.copyWith(category: cat)),
      );
    }
    // id bazlı deduplikasyon
    final seen = <String>{};
    final unique = <TabuWord>[];
    for (final w in result) {
      if (seen.add(w.id)) unique.add(w);
    }
    return unique;
  }

  String? _categoryFromPath(String path) {
    // Örn: assets/words/tr_foods.json -> foods
    final file = path.split('/').last; // tr_foods.json
    final name = file.split('.').first; // tr_foods
    final parts = name.split('_');
    if (parts.length >= 2) return parts.sublist(1).join('_');
    return null;
  }
}
