import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../../team/application/team_providers.dart';
import '../../settings/application/settings_providers.dart';
import 'play_screen.dart';
import 'final_result_screen.dart';
import '../../history/application/match_history_view_model.dart';

class MatchScreen extends ConsumerWidget {
  const MatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsState = ref.watch(teamsProvider);
    final settings = ref.watch(gameSettingsProvider);
    return GameScaffold(
      appBar: AppBar(title: const Text('Maç')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Raunt: ${teamsState.roundNumber}/${settings.totalRounds}'),
            const SizedBox(height: 8),
            GlassCard(
              child: Text(
                'Sıradaki: ${teamsState.teams.isEmpty ? '-' : teamsState.currentTeam.name}',
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: teamsState.teams.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final t = teamsState.teams[i];
                  return GlassCard(
                    child: Row(
                      children: [
                        Expanded(child: Text(t.name)),
                        Text('${t.score}'),
                      ],
                    ),
                  );
                },
              ),
            ),
            ElevatedButton.icon(
              onPressed: teamsState.teams.isEmpty
                  ? null
                  : () async {
                      final result = await Navigator.of(context)
                          .push<Map<String, int>>(
                            MaterialPageRoute(
                              builder: (_) => const PlayScreen(
                                autoStart: true,
                                teamRoundMode: true,
                              ),
                            ),
                          );
                      final score = result?['score'] ?? 0;
                      ref
                          .read(teamsProvider.notifier)
                          .addScoreToCurrentTeam(score);
                      ref.read(teamsProvider.notifier).nextTurn();
                      // Maç bitti mi?
                      final st = ref.read(teamsProvider);
                      final totalRounds = ref
                          .read(gameSettingsProvider)
                          .totalRounds;
                      if (st.roundNumber > totalRounds) {
                        await ref
                            .read(matchHistoryViewModelProvider)
                            .saveFromState(st, ref.read(gameSettingsProvider));
                        if (context.mounted) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const FinalResultScreen(),
                            ),
                          );
                        }
                      }
                    },
              icon: const Icon(Icons.play_arrow),
              label: const Text('Turu Oyna'),
            ),
          ],
        ),
      ),
    );
  }
}
