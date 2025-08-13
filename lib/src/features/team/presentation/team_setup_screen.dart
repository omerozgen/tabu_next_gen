import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/team_providers.dart';
import '../domain/team.dart';
import '../../play/presentation/match_screen.dart';

class TeamSetupScreen extends ConsumerStatefulWidget {
  const TeamSetupScreen({super.key});

  @override
  ConsumerState<TeamSetupScreen> createState() => _TeamSetupScreenState();
}

class _TeamSetupScreenState extends ConsumerState<TeamSetupScreen> {
  final controllers = <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
  ];

  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Takım Kur')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (int i = 0; i < controllers.length; i++) ...[
              TextField(
                controller: controllers[i],
                decoration: InputDecoration(
                  labelText: 'Takım ${i + 1} adı',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() => controllers.add(TextEditingController()));
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Takım Ekle'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    final names = controllers
                        .map((c) => c.text.trim())
                        .where((t) => t.isNotEmpty)
                        .toList();
                    if (names.length < 2) return;
                    final teams = names
                        .map((n) => Team(name: n, score: 0))
                        .toList();
                    ref.read(teamsProvider.notifier).setTeams(teams);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const MatchScreen()),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Maça Başla'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
