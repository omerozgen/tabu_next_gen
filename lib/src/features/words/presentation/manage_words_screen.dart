import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../application/word_providers.dart';
import '../../../app/ui/game_scaffold.dart';
import '../../../app/ui/glass_card.dart';
import '../application/words_view_model.dart';
import '../domain/word.dart';
import '../../settings/application/ui_settings_providers.dart';

class ManageWordsScreen extends ConsumerStatefulWidget {
  final bool autoOpenAdd;
  const ManageWordsScreen({super.key, this.autoOpenAdd = false});

  @override
  ConsumerState<ManageWordsScreen> createState() => _ManageWordsScreenState();
}

class _ManageWordsScreenState extends ConsumerState<ManageWordsScreen> {
  bool _didAutoOpen = false;

  @override
  Widget build(BuildContext context) {
    final wordsVM = ref.watch(wordsViewModelProvider);
    final wordsAsync = wordsVM.watchCustomOnly();

    if (widget.autoOpenAdd && !_didAutoOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _didAutoOpen = true;
        _openAddWordSheet(context, ref);
      });
    }

    return GameScaffold(
      appBar: AppBar(title: const Text('Kelimeleri Yönet')),
      body: wordsAsync.when(
        data: (words) {
          if (words.isEmpty) {
            return Center(
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Henüz özel kelimen yok'),
                    const SizedBox(height: 8),
                    const Text('Aşağıdaki + butonundan ekleyebilirsin.'),
                  ],
                ),
              ),
            );
          }
          // kategoriye göre gruplandır
          final map = <String, List<TabuWord>>{};
          for (final w in words) {
            final key = (w.category ?? 'Benim Listem');
            map.putIfAbsent(key, () => <TabuWord>[]).add(w);
          }
          final categories = map.keys.toList()..sort();
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: categories.length,
            itemBuilder: (_, idx) {
              final cat = categories[idx];
              final list = map[cat]!;
              return GlassCard(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(12),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text('$cat (${list.length})'),
                  children: [
                    for (final w in list)
                      ListTile(
                        title: Text(
                          w.mainWord,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          w.forbiddenWords.join(', '),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Hata: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddWordSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: OutlinedButton.icon(
          onPressed: () async {
            await ref.read(wordsViewModelProvider).clearRecentHistory();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Yakın geçmiş temizlendi')),
            );
          },
          icon: const Icon(Icons.history),
          label: const Text('Yakın Geçmişi Temizle'),
        ),
      ),
    );
  }

  void _openAddWordSheet(BuildContext context, WidgetRef ref) {
    final mainController = TextEditingController();
    final f1 = TextEditingController();
    final f2 = TextEditingController();
    final f3 = TextEditingController();
    final f4 = TextEditingController();
    final f5 = TextEditingController();
    final categoryController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        bool showMainError = false;
        bool showForbiddenError = false;

        Future<void> submit({required bool closeAfter}) async {
          final mainWord = mainController.text.trim();
          final category = categoryController.text.trim().isEmpty
              ? null
              : categoryController.text.trim();
          final parts = [
            f1.text,
            f2.text,
            f3.text,
            f4.text,
            f5.text,
          ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

          if (mainWord.isEmpty || parts.isEmpty) {
            // inline hata göstermek için StatefulBuilder içinden setState gerek
            return;
          }

          final word = TabuWord(
            mainWord: mainWord,
            forbiddenWords: parts,
            category: category,
          );
          await ref.read(wordsViewModelProvider).add(word);
          if (ref.read(uiSettingsProvider).hapticsEnabled) {
            HapticFeedback.lightImpact();
          }
          if (closeAfter) {
            if (context.mounted) Navigator.of(sheetContext).pop();
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Kelime eklendi')));
          } else {
            // Temizle ve odak ana kelimeye
            mainController.clear();
            f1.clear();
            f2.clear();
            f3.clear();
            f4.clear();
            f5.clear();
            // kategori sabit kalabilir, kullanıcı isterse değiştirir
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Kaydedildi. Başka ekleyebilirsin.'),
              ),
            );
          }
        }

        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: 16 + MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Yeni Kelime Ekle',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mainController,
                    decoration: InputDecoration(
                      labelText: 'Ana Kelime',
                      border: const OutlineInputBorder(),
                      errorText: showMainError ? 'Gerekli' : null,
                    ),
                    onChanged: (_) {
                      if (showMainError) {
                        setState(() => showMainError = false);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Kategori (opsiyonel)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Yasak Kelimeler'),
                  const SizedBox(height: 8),
                  _ForbiddenField(controller: f1, hint: '1. yasak kelime'),
                  const SizedBox(height: 8),
                  _ForbiddenField(controller: f2, hint: '2. yasak kelime'),
                  const SizedBox(height: 8),
                  _ForbiddenField(controller: f3, hint: '3. yasak kelime'),
                  const SizedBox(height: 8),
                  _ForbiddenField(controller: f4, hint: '4. yasak kelime'),
                  const SizedBox(height: 8),
                  _ForbiddenField(controller: f5, hint: '5. yasak kelime'),
                  if (showForbiddenError) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'En az bir yasak kelime girin',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final parts =
                                [f1.text, f2.text, f3.text, f4.text, f5.text]
                                    .map((e) => e.trim())
                                    .where((e) => e.isNotEmpty)
                                    .toList();
                            setState(() {
                              showMainError = mainController.text
                                  .trim()
                                  .isEmpty;
                              showForbiddenError = parts.isEmpty;
                            });
                            if (!showMainError && !showForbiddenError) {
                              submit(closeAfter: false);
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Ekle ve Yeni'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final parts =
                                [f1.text, f2.text, f3.text, f4.text, f5.text]
                                    .map((e) => e.trim())
                                    .where((e) => e.isNotEmpty)
                                    .toList();
                            setState(() {
                              showMainError = mainController.text
                                  .trim()
                                  .isEmpty;
                              showForbiddenError = parts.isEmpty;
                            });
                            if (!showMainError && !showForbiddenError) {
                              submit(closeAfter: true);
                            }
                          },
                          icon: const Icon(Icons.save),
                          label: const Text('Ekle ve Kapat'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      mainController.dispose();
      f1.dispose();
      f2.dispose();
      f3.dispose();
      f4.dispose();
      f5.dispose();
      categoryController.dispose();
    });
  }
}

class _ForbiddenField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  const _ForbiddenField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: hint),
    );
  }
}
