import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../../../app/ui/neon_button.dart';
import '../application/settings_providers.dart';
import '../application/ui_settings_providers.dart';
// ignore: unused_import
import '../../play/application/play_providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _secondsController;
  late final TextEditingController _passLimitController;
  late final TextEditingController _tabooPenaltyController;
  late final TextEditingController _totalRoundsController;

  @override
  void initState() {
    super.initState();
    final seconds = ref.read(gameSettingsProvider).roundSeconds;
    _secondsController = TextEditingController(text: seconds.toString());
    final passLimit = ref.read(gameSettingsProvider).passLimit;
    _passLimitController = TextEditingController(text: passLimit.toString());
    final penalty = ref.read(gameSettingsProvider).tabooPenalty;
    _tabooPenaltyController = TextEditingController(text: penalty.toString());
    final totalRounds = ref.read(gameSettingsProvider).totalRounds;
    _totalRoundsController = TextEditingController(
      text: totalRounds.toString(),
    );
  }

  @override
  void dispose() {
    _secondsController.dispose();
    _passLimitController.dispose();
    _tabooPenaltyController.dispose();
    _totalRoundsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(gameSettingsProvider);
    final ui = ref.watch(uiSettingsProvider);
    return GameScaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kaynak seçimi kaldırıldı; ayarlar ekranından da gizlendi
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.vibration, size: 18),
                        SizedBox(width: 8),
                        Text('Görsel/Deneyim Ayarları'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      title: const Text('Ses Efektleri'),
                      value: ui.soundEnabled,
                      onChanged: (v) => ref
                          .read(uiSettingsProvider.notifier)
                          .setSoundEnabled(v),
                    ),
                    SwitchListTile.adaptive(
                      title: const Text('Haptik Titreşim'),
                      value: ui.hapticsEnabled,
                      onChanged: (v) => ref
                          .read(uiSettingsProvider.notifier)
                          .setHapticsEnabled(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.settings_input_component, size: 18),
                        SizedBox(width: 8),
                        Text('Oyun Parametreleri'),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _LabeledField(
                      label: 'Tur Süresi (sn)',
                      controller: _secondsController,
                      hint: 'örn. 90',
                    ),
                    const SizedBox(height: 12),
                    _LabeledField(
                      label: 'Pas Hakkı (raunt başına)',
                      controller: _passLimitController,
                      hint: 'örn. 3',
                    ),
                    const SizedBox(height: 12),
                    _LabeledField(
                      label: 'Tabu Cezası (puan)',
                      controller: _tabooPenaltyController,
                      hint: 'örn. 1',
                    ),
                    const SizedBox(height: 12),
                    _LabeledField(
                      label: 'Toplam Raunt',
                      controller: _totalRoundsController,
                      hint: 'örn. 4',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              NeonButton(
                onPressed: () async {
                  final seconds = int.tryParse(_secondsController.text.trim());
                  final passLimit = int.tryParse(
                    _passLimitController.text.trim(),
                  );
                  final penalty = int.tryParse(
                    _tabooPenaltyController.text.trim(),
                  );
                  final totalRounds = int.tryParse(
                    _totalRoundsController.text.trim(),
                  );
                  if (seconds == null || seconds <= 10 || seconds >= 600) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tur süresi 10-600 arasında olmalı'),
                      ),
                    );
                    return;
                  }
                  if (passLimit == null || passLimit < 0 || passLimit > 20) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Pas hakkı 0-20 aralığında olmalı'),
                      ),
                    );
                    return;
                  }
                  if (penalty == null || penalty < 0 || penalty > 10) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tabu cezası 0-10 aralığında olmalı'),
                      ),
                    );
                    return;
                  }
                  if (totalRounds == null ||
                      totalRounds < 1 ||
                      totalRounds > 20) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Toplam raunt 1-20 aralığında olmalı'),
                      ),
                    );
                    return;
                  }
                  final messenger = ScaffoldMessenger.of(context);
                  final notifier = ref.read(gameSettingsProvider.notifier);
                  await notifier.setRoundSeconds(seconds);
                  await notifier.setPassLimit(passLimit);
                  await notifier.setTabooPenalty(penalty);
                  await notifier.setTotalRounds(totalRounds);
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Ayarlar kaydedildi')),
                  );
                },
                icon: Icons.save,
                child: const Text('Kaydet'),
              ),
              const SizedBox(height: 12),
              GlassCard(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Geçerli: Süre ${settings.roundSeconds} sn, Pas ${settings.passLimit}, Cezası ${settings.tabooPenalty}, Raunt ${settings.totalRounds}',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: hint,
          ),
        ),
      ],
    );
  }
}
