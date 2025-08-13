class Team {
  final String name;
  final int score;
  final int? color; // ARGB renk kodu (UI katmanı Color()'a dönüştürür)

  const Team({required this.name, required this.score, this.color});

  Team copyWith({String? name, int? score, int? color}) => Team(
    name: name ?? this.name,
    score: score ?? this.score,
    color: color ?? this.color,
  );
}
