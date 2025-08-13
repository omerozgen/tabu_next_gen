import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../../../app/ui/neon_button.dart';
import '../../../app/ui/circular_timer.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../app/ui/game_card_frame.dart';
import '../../../app/ui/forbidden_list.dart';
import '../../settings/application/settings_providers.dart';
import '../application/play_view_model.dart';
import '../application/play_providers.dart';
import '../../words/application/word_providers.dart';
// ignore: unused_import
import '../../words/presentation/word_source_selector.dart';
import '../../words/presentation/category_labels.dart';
import '../../settings/application/ui_settings_providers.dart';
import '../../../app/ui/audio_feedback.dart';
import '../../../app/ui/game_palette.dart';
import 'result_screen.dart';
// import '../../words/presentation/manage_words_screen.dart';
// import '../../team/presentation/team_setup_screen.dart';
// import '../../settings/presentation/settings_screen.dart';

class PlayScreen extends ConsumerStatefulWidget {
  final bool autoStart;
  final bool teamRoundMode; // takım modundan gelindiyse true
  const PlayScreen({
    super.key,
    this.autoStart = false,
    this.teamRoundMode = false,
  });

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WakelockPlus.enable();
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(playViewModelProvider.notifier).start();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(playViewModelProvider.notifier);
    final game = ref.read(playViewModelProvider);
    if (!game.isRunning) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      controller.pause();
    } else if (state == AppLifecycleState.resumed) {
      controller.resume();
    }
    super.didChangeAppLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(playViewModelProvider);
    final controller = ref.read(playViewModelProvider.notifier);
    final settings = ref.watch(gameSettingsProvider);
    final wordsAsync = ref.watch(allWordsProvider);
    final selectedCats = ref.watch(selectedCategoriesProvider);
    // kaynak seçimi kaldırıldı
    final ui = ref.watch(uiSettingsProvider);
    // build içinde dinleyici: ref.listen kullanımı burada güvenli
    ref.listen(playViewModelProvider, (prev, next) {
      final sounds = ref.read(uiSettingsProvider).soundEnabled;
      if (!sounds) return;
      if ((prev == null || !prev.isRunning) && next.isRunning) {
        AudioFeedback.playStart();
      }
      if (prev != null && prev.isRunning && !next.isRunning) {
        AudioFeedback.playEnd();
      }
      if (next.isRunning &&
          next.remainingSeconds > 0 &&
          next.remainingSeconds <= 10 &&
          (prev == null || prev.remainingSeconds != next.remainingSeconds)) {
        AudioFeedback.playTick();
      }
    });
    final screenWidth = MediaQuery.of(context).size.width;
    final double timerSize = screenWidth * 0.18 < 64
        ? 64
        : (screenWidth * 0.18 > 120 ? 120 : screenWidth * 0.18);

    return GameScaffold(
      appBar: AppBar(title: const Text('Oyun')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircularTimer(
                  progress: settings.roundSeconds == 0
                      ? 0
                      : (game.remainingSeconds / settings.roundSeconds)
                            .clamp(0, 1)
                            .toDouble(),
                  label: '${game.remainingSeconds}s',
                  size: timerSize,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Skor'),
                        Text(
                          '${game.score}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!game.isRunning && game.history.isNotEmpty) ...[
              // Oyun bitti: sadece sonuç görünümü
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.emoji_events, color: Colors.amber, size: 26),
                        SizedBox(width: 8),
                        Text(
                          'Oyun Bitti',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Skor rozeti
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [GamePalette.primary, GamePalette.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x55000000),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Skor',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${game.score}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ResultStat(
                          icon: Icons.check_circle,
                          label: 'Doğru',
                          value:
                              '${game.history.length - game.tabooCount - game.passCount}',
                          color: Colors.green,
                        ),
                        _ResultStat(
                          icon: Icons.block,
                          label: 'Tabu',
                          value: '${game.tabooCount}',
                          color: Colors.red,
                        ),
                        _ResultStat(
                          icon: Icons.skip_next,
                          label: 'Pas',
                          value: '${game.passCount}',
                          color: Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (widget.teamRoundMode) ...[
                      NeonButton(
                        onPressed: () {
                          Navigator.of(context).pop({
                            'score': game.score,
                            'taboo': game.tabooCount,
                            'pass': game.passCount,
                          });
                        },
                        icon: Icons.check,
                        child: const Text('Turu Tamamla'),
                      ),
                      const SizedBox(height: 8),
                    ],
                    NeonButton(
                      onPressed: () => controller.start(),
                      icon: Icons.refresh,
                      child: const Text('Yeni Oyun'),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ResultScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.list),
                        label: const Text('Detaylar'),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (!game.isRunning) ...[
              const SizedBox(height: 8),
              // Kaynak seçimi (sade)
              // Kaynak seçimi kaldırıldı; kategori seçimi tüm listeyi kapsıyor
              // Kategori seçimi (başlık + kısa aksiyonlar + kaydırılabilir chip listesi)
              wordsAsync.when(
                data: (words) {
                  final categories = <String?>{...words.map((w) => w.category)}
                    ..removeWhere((e) => e == null)
                    ..add(customCategoryKey);
                  if (categories.isEmpty) return const SizedBox.shrink();
                  final selectedCount = selectedCats.length;
                  return GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.category, size: 18),
                                const SizedBox(width: 8),
                                const Text('Kategoriler'),
                              ],
                            ),
                            if (selectedCount > 0)
                              Text(
                                '$selectedCount seçili',
                                style: const TextStyle(color: Colors.white70),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                ref
                                    .read(selectedCategoriesProvider.notifier)
                                    .state = categories
                                    .cast<String?>()
                                    .toSet();
                              },
                              child: const Text('Tümünü Seç'),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () {
                                ref
                                        .read(
                                          selectedCategoriesProvider.notifier,
                                        )
                                        .state =
                                    <String?>{};
                              },
                              child: const Text('Seçimleri Temizle'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in categories)
                              FilterChip(
                                avatar: Icon(
                                  categoryIcon(
                                    c == customCategoryKey ? 'words' : c!,
                                  ),
                                  size: 18,
                                  color: Colors.white70,
                                ),
                                label: Text(
                                  c == customCategoryKey
                                      ? 'Benim Listem'
                                      : localizeCategory(c!),
                                ),
                                selected: selectedCats.contains(c),
                                onSelected: (sel) {
                                  final set = {...selectedCats};
                                  if (sel) {
                                    set.add(c);
                                  } else {
                                    set.remove(c);
                                  }
                                  ref
                                          .read(
                                            selectedCategoriesProvider.notifier,
                                          )
                                          .state =
                                      set;
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              Center(
                child: NeonButton(
                  onPressed: () async {
                    // Kaynak seçimi kaldırıldığı için doğrudan başlat
                    controller.start();
                  },
                  icon: Icons.play_arrow,
                  child: const Text('Başlat'),
                ),
              ),
              if (game.currentIndex > 0) ...[
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Sonuç Özeti',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Skor: ${game.score}'),
                      Text('Tabu: ${game.tabooCount}'),
                      Text('Pas: ${game.passCount}'),
                    ],
                  ),
                ),
              ],
            ] else ...[
              if (game.isPaused) ...[
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text('Duraklatıldı'),
                      const SizedBox(height: 8),
                      NeonButton(
                        onPressed: () =>
                            ref.read(playViewModelProvider.notifier).resume(),
                        icon: Icons.play_arrow,
                        child: const Text('Devam Et'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    if (details.primaryVelocity == null) return;
                    if (details.primaryVelocity! > 250) {
                      // sağa hızlı kaydırma = Bildi
                      HapticFeedback.mediumImpact();
                      controller.markCorrect();
                    } else if (details.primaryVelocity! < -250) {
                      // sola hızlı kaydırma = Tabu
                      HapticFeedback.heavyImpact();
                      controller.markTaboo();
                    }
                  },
                  onVerticalDragEnd: (details) {
                    if (details.primaryVelocity == null) return;
                    if (details.primaryVelocity! > 250) {
                      // aşağı kaydırma = Pas
                      HapticFeedback.selectionClick();
                      controller.pass();
                    }
                  },
                  child: _GameCard(
                    key: ValueKey(game.currentWord?.mainWord ?? '-'),
                    word: game.currentWord?.mainWord ?? '-',
                    category: game.currentWord?.category,
                    forbidden: game.currentWord?.forbiddenWords ?? const [],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: NeonButton(
                      onPressed: () {
                        if (ui.hapticsEnabled) HapticFeedback.mediumImpact();
                        if (ui.soundEnabled) {
                          AudioFeedback.playCorrect();
                        }
                        controller.markCorrect();
                      },
                      color: Colors.green,
                      child: const Text('Bildi'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NeonButton(
                      onPressed: () {
                        if (ui.hapticsEnabled) HapticFeedback.heavyImpact();
                        if (ui.soundEnabled) {
                          AudioFeedback.playTaboo();
                        }
                        controller.markTaboo();
                      },
                      color: Colors.red,
                      child: const Text('Tabu'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: NeonButton(
                      onPressed: game.passCount >= settings.passLimit
                          ? null
                          : () {
                              if (ui.hapticsEnabled) {
                                HapticFeedback.selectionClick();
                              }
                              if (ui.soundEnabled) {
                                AudioFeedback.playPass();
                              }
                              controller.pass();
                            },
                      color: Colors.blueGrey,
                      child: const Text('Pas'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NeonButton(
                      onPressed: () {
                        if (ui.hapticsEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        if (ui.soundEnabled) {
                          AudioFeedback.playEnd();
                        }
                        controller.end();
                      },
                      color: Colors.deepPurple,
                      child: const Text('Bitir'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Tabu: ${game.tabooCount}  •  Pas: ${game.passCount}/${settings.passLimit}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    if (game.history.isEmpty) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ResultScreen()),
                    );
                  },
                  icon: const Icon(Icons.list),
                  label: const Text('Detaylar'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Başlangıç seçenekleri alt sayfası kaldırıldı (kaynak seçimi sadeleştirildi)

class _GameCard extends StatelessWidget {
  final String word;
  final String? category;
  final List<String> forbidden;
  const _GameCard({
    super.key,
    required this.word,
    required this.category,
    required this.forbidden,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: GameCardFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                word,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 18),
            ForbiddenList(items: forbidden),
          ],
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _ResultStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}
