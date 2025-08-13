import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../application/play_view_model.dart';
import '../domain/word_play.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(playViewModelProvider);
    final vm = ref.read(playViewModelProvider.notifier);
    final items = game.history;
    return GameScaffold(
      appBar: AppBar(title: const Text('Sonuç Detayları')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Toplam: ${vm.totalPlayed}  •  Doğru: ${vm.correctCount}  •  Tabu: ${vm.tabooCountSummary}  •  Pas: ${vm.passCountSummary}',
                  ),
                  const SizedBox(height: 8),
                  _RateBar(
                    label: 'Doğru',
                    value: vm.successRate,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 6),
                  _RateBar(
                    label: 'Tabu',
                    value: vm.tabooRate,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 6),
                  _RateBar(
                    label: 'Pas',
                    value: vm.passRate,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final item = items[i];
                return GlassCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.word.mainWord,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.word.forbiddenWords.join(', '),
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      _OutcomeChip(outcome: item.outcome),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OutcomeChip extends StatelessWidget {
  final PlayOutcome outcome;
  const _OutcomeChip({required this.outcome});

  @override
  Widget build(BuildContext context) {
    switch (outcome) {
      case PlayOutcome.correct:
        return const Chip(label: Text('Bildi'));
      case PlayOutcome.taboo:
        return const Chip(label: Text('Tabu'));
      case PlayOutcome.pass:
        return const Chip(label: Text('Pas'));
    }
  }
}

class _RateBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _RateBar({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 60, child: Text(label)),
        const SizedBox(width: 8),
        Expanded(
          child: LinearProgressIndicator(
            value: value.clamp(0, 1),
            color: color,
            backgroundColor: color.withValues(alpha: 0.2),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(value * 100).toStringAsFixed(0)}%'),
      ],
    );
  }
}
