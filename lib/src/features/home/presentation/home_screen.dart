import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../../../app/ui/neon_button.dart';
import '../../../app/ui/game_palette.dart';
import '../../play/presentation/play_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../words/presentation/manage_words_screen.dart';
import '../../team/presentation/team_setup_screen.dart';
import '../../history/presentation/match_history_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GameScaffold(
      appBar: AppBar(
        title: const Text('Tabu Next Gen'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 12),
            GlassCard(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Modern Tabu Deneyimi',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Takım kur, ayarları özelleştir, oyuna dal! ✨',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            NeonButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const PlayScreen())),
              icon: Icons.play_arrow,
              color: GamePalette.accent,
              child: const Text('Oyuna Başla'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: NeonButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            const ManageWordsScreen(autoOpenAdd: true),
                      ),
                    ),
                    icon: Icons.library_add,
                    color: GamePalette.secondary,
                    child: const Text('Kelime Ekle'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NeonButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MatchHistoryScreen(),
                      ),
                    ),
                    icon: Icons.history,
                    color: const Color(0xFF6366F1),
                    child: const Text('Geçmiş'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: NeonButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const TeamSetupScreen(),
                      ),
                    ),
                    icon: Icons.group,
                    child: const Text('Takım Modu'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NeonButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                    icon: Icons.settings,
                    color: GamePalette.warning,
                    child: const Text('Ayarlar'),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              'Türkçe kelime havuzu tekrarları minimize edilmiştir. Kendi kartlarını da ekleyebilirsin.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
