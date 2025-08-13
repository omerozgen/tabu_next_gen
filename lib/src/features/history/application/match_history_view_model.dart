import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../../core/hive/hive_manager.dart';
import '../../team/application/team_providers.dart';
import '../../settings/application/settings_providers.dart';

final matchHistoryViewModelProvider = Provider<MatchHistoryViewModel>((ref) {
  return MatchHistoryViewModel(ref);
});

final matchHistoryListProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final box = Hive.box(HiveManager.matchesBoxName);
  final result = <Map<String, dynamic>>[];
  for (final key in box.keys) {
    final value = box.get(key);
    if (value is Map) {
      result.add({'_key': key, ...value.cast<String, dynamic>()});
    }
  }
  // Son eklenen üste gelsin
  result.sort((a, b) => (b['date'] as int).compareTo(a['date'] as int));
  return result;
});

class MatchHistoryViewModel {
  final Ref ref;
  MatchHistoryViewModel(this.ref);

  Future<void> saveFromState(
    TeamsState teamsState,
    GameSettings settings,
  ) async {
    final box = Hive.box(HiveManager.matchesBoxName);
    final teams = teamsState.teams
        .map((t) => {'name': t.name, 'score': t.score, 'color': t.color})
        .toList();
    final record = <String, dynamic>{
      'date': DateTime.now().millisecondsSinceEpoch,
      'teams': teams,
      'roundScores': teamsState.roundScores,
      'settings': {
        'roundSeconds': settings.roundSeconds,
        'passLimit': settings.passLimit,
        'tabooPenalty': settings.tabooPenalty,
        'totalRounds': settings.totalRounds,
        'defaultWordSource': settings.defaultWordSource.name,
      },
    };
    await box.add(record);
    // Listeyi yenile
    ref.invalidate(matchHistoryListProvider);
  }

  Future<void> deleteByKey(dynamic key) async {
    final box = Hive.box(HiveManager.matchesBoxName);
    await box.delete(key);
    ref.invalidate(matchHistoryListProvider);
  }

  Future<void> clearAll() async {
    final box = Hive.box(HiveManager.matchesBoxName);
    await box.clear();
    ref.invalidate(matchHistoryListProvider);
  }
}
