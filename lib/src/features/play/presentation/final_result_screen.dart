import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../../team/application/team_providers.dart';

class FinalResultScreen extends ConsumerWidget {
  const FinalResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsState = ref.watch(teamsProvider);
    final teams = teamsState.teams;
    final sorted = [...teams]..sort((a, b) => b.score.compareTo(a.score));
    return GameScaffold(
      appBar: AppBar(title: const Text('Maç Sonucu')),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (_, i) {
                final t = sorted[i];
                return GlassCard(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 28, child: Text('#${i + 1}')),
                      _TeamDot(color: t.color),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t.name)),
                      Text('${t.score}'),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 0),
              itemCount: sorted.length,
            ),
          ),
          // Raunt bazlı skor grafiği (basit çubuk grafik)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Raunt Bazlı Skorlar'),
                const SizedBox(height: 8),
                for (int r = 0; r < teamsState.roundScores.length; r++) ...[
                  GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: _RoundBarRow(
                      roundIndex: r + 1,
                      scores: teamsState.roundScores[r],
                      teams: teams,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).popUntil((r) => r.isFirst),
                    icon: const Icon(Icons.home),
                    label: const Text('Ana Sayfa'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(teamsProvider.notifier).resetMatch();
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Yeniden Başlat'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBarRow extends StatelessWidget {
  final int roundIndex;
  final List<int> scores;
  final List<dynamic> teams; // Team tipini import etmemek için dynamic kabul
  const _RoundBarRow({
    required this.roundIndex,
    required this.scores,
    required this.teams,
  });

  @override
  Widget build(BuildContext context) {
    final maxScore = scores.isEmpty
        ? 0
        : (scores.reduce((a, b) => a > b ? a : b)).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Raunt $roundIndex'),
        const SizedBox(height: 4),
        for (int i = 0; i < scores.length; i++)
          Row(
            children: [
              SizedBox(
                width: 140,
                child: Row(
                  children: [
                    _TeamDot(color: teams[i].color),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${teams[i].name}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: maxScore == 0 ? 0 : (scores[i] / maxScore).clamp(0, 1),
                  color: teams[i].color == null ? null : Color(teams[i].color),
                  backgroundColor: teams[i].color == null
                      ? null
                      : Color(teams[i].color).withValues(alpha: 0.2),
                ),
              ),
              const SizedBox(width: 8),
              Text('${scores[i]}'),
            ],
          ),
      ],
    );
  }
}

class _TeamDot extends StatelessWidget {
  final int? color;
  const _TeamDot({this.color});

  @override
  Widget build(BuildContext context) {
    final c = color == null ? Colors.grey : Color(color!);
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
  }
}
