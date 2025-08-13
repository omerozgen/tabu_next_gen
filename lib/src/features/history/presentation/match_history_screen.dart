import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../application/match_history_view_model.dart';

class MatchHistoryScreen extends ConsumerWidget {
  const MatchHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listAsync = ref.watch(matchHistoryListProvider);
    final vm = ref.watch(matchHistoryViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Maç Geçmişi')),
      body: listAsync.when(
        data: (items) => items.isEmpty
            ? const Center(child: Text('Kayıt yok'))
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final it = items[i];
                  final date = DateTime.fromMillisecondsSinceEpoch(
                    it['date'] as int,
                  );
                  final teams = (it['teams'] as List)
                      .cast<Map>()
                      .map((m) => m['name'])
                      .join(' vs ');
                  final total = (it['teams'] as List)
                      .cast<Map>()
                      .map((m) => (m['score'] as int))
                      .fold<int>(0, (a, b) => a + b);
                  return ListTile(
                    title: Text(teams.toString()),
                    subtitle: Text(date.toString()),
                    trailing: Text('Toplam: $total'),
                    onLongPress: () async {
                      await vm.deleteByKey(it['_key']);
                    },
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Hata: $e')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async => vm.clearAll(),
        icon: const Icon(Icons.delete_forever),
        label: const Text('Hepsini Sil'),
      ),
    );
  }
}
