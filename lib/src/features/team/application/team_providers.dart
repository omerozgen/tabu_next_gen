import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/team.dart';

class TeamsState {
  final List<Team> teams;
  final int currentTeamIndex;
  final int roundNumber;
  final List<List<int>> roundScores; // [round][teamIndex] = score

  const TeamsState({
    required this.teams,
    required this.currentTeamIndex,
    required this.roundNumber,
    required this.roundScores,
  });

  Team get currentTeam => teams[currentTeamIndex];

  TeamsState copyWith({
    List<Team>? teams,
    int? currentTeamIndex,
    int? roundNumber,
    List<List<int>>? roundScores,
  }) => TeamsState(
    teams: teams ?? this.teams,
    currentTeamIndex: currentTeamIndex ?? this.currentTeamIndex,
    roundNumber: roundNumber ?? this.roundNumber,
    roundScores: roundScores ?? this.roundScores,
  );

  factory TeamsState.initial() => const TeamsState(
    teams: [],
    currentTeamIndex: 0,
    roundNumber: 1,
    roundScores: [],
  );
}

// MVVM isimlendirme: TeamsViewModel
final teamsProvider = NotifierProvider<TeamsViewModel, TeamsState>(
  TeamsViewModel.new,
);

class TeamsViewModel extends Notifier<TeamsState> {
  @override
  TeamsState build() => TeamsState.initial();

  void setTeams(List<Team> teams) {
    // Varsayılan renk seti
    const palette = <int>[
      0xFF1E88E5, // mavi
      0xFFD81B60, // pembe
      0xFF43A047, // yeşil
      0xFFF4511E, // turuncu
      0xFF8E24AA, // mor
      0xFF00897B, // teal
    ];
    final colored = [
      for (int i = 0; i < teams.length; i++)
        teams[i].copyWith(color: teams[i].color ?? palette[i % palette.length]),
    ];
    state = state.copyWith(
      teams: colored,
      currentTeamIndex: 0,
      roundNumber: 1,
      roundScores: [],
    );
  }

  void addScoreToCurrentTeam(int delta) {
    if (state.teams.isEmpty) return;
    final idx = state.currentTeamIndex;
    final updated = [...state.teams];
    updated[idx] = updated[idx].copyWith(score: updated[idx].score + delta);
    // update per-round scores
    final rIdx = state.roundNumber - 1;
    final scores = _ensureRoundRow(state.roundScores, rIdx, state.teams.length);
    scores[rIdx][idx] = (scores[rIdx][idx] + delta);
    state = state.copyWith(teams: updated, roundScores: scores);
  }

  void nextTurn() {
    if (state.teams.isEmpty) return;
    final nextIdx = (state.currentTeamIndex + 1) % state.teams.length;
    final nextRound = nextIdx == 0 ? state.roundNumber + 1 : state.roundNumber;
    state = state.copyWith(currentTeamIndex: nextIdx, roundNumber: nextRound);
  }

  void resetMatch() {
    if (state.teams.isEmpty) return;
    final resetTeams = state.teams
        .map((t) => t.copyWith(score: 0))
        .toList(growable: false);
    state = state.copyWith(
      teams: resetTeams,
      currentTeamIndex: 0,
      roundNumber: 1,
      roundScores: [],
    );
  }

  // Helpers
  List<List<int>> _ensureRoundRow(
    List<List<int>> existing,
    int roundIndex,
    int teamCount,
  ) {
    final list = existing.map((e) => [...e]).toList();
    while (list.length <= roundIndex) {
      list.add(List<int>.filled(teamCount, 0, growable: false));
    }
    // Ensure row length equals teamCount
    if (list[roundIndex].length != teamCount) {
      final newRow = List<int>.filled(teamCount, 0, growable: false);
      for (int i = 0; i < list[roundIndex].length && i < teamCount; i++) {
        newRow[i] = list[roundIndex][i];
      }
      list[roundIndex] = newRow;
    }
    return list;
  }
}
