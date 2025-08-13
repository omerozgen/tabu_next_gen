class TabuWord {
  final String mainWord;
  final List<String> forbiddenWords;
  final String? category;

  const TabuWord({
    required this.mainWord,
    required this.forbiddenWords,
    this.category,
  });

  // Deterministik benzersiz kimlik: ana kelime + yasak kelimeler (küçük harf)
  String get id {
    final normalizedMain = mainWord.toLowerCase().trim();
    final normalizedForbidden =
        forbiddenWords.map((e) => e.toLowerCase().trim()).toList()..sort();
    return '$normalizedMain|${normalizedForbidden.join(',')}';
  }

  factory TabuWord.fromMap(Map<String, dynamic> map) {
    return TabuWord(
      mainWord: map['mainWord'] as String,
      forbiddenWords: List<String>.from(map['forbiddenWords'] as List<dynamic>),
      category: map['category'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'mainWord': mainWord,
    'forbiddenWords': forbiddenWords,
    if (category != null) 'category': category,
  };

  TabuWord copyWith({
    String? mainWord,
    List<String>? forbiddenWords,
    String? category,
  }) {
    return TabuWord(
      mainWord: mainWord ?? this.mainWord,
      forbiddenWords: forbiddenWords ?? this.forbiddenWords,
      category: category ?? this.category,
    );
  }
}
