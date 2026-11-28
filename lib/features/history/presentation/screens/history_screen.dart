import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../game/presentation/providers/game_providers.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpiar historial'),
        content: const Text(
          'Se borrarán todas las partidas (también las en curso). '
          'No se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => ctx.pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => ctx.pop(true),
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(gameRepositoryProvider).clearHistory();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(gamesProvider);
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          IconButton(
            tooltip: 'Limpiar historial',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: (games.value?.isEmpty ?? true)
                ? null
                : () => _confirmClear(context, ref),
          ),
        ],
      ),
      body: games.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('Sin partidas todavía'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final g = list[i];
              final ranking = g.ranking;
              return Dismissible(
                key: ValueKey('game-${g.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete_outline),
                ),
                onDismissed: (_) =>
                    ref.read(gameRepositoryProvider).deleteGame(g.id),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.push('/game/${g.id}/summary'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  fmt.format(g.createdAt),
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              Chip(
                                label: Text(
                                  g.isFinished
                                      ? 'Finalizada'
                                      : 'Ronda ${g.currentRound}/${g.totalRounds}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final r in ranking)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Expanded(child: Text(r.player.name)),
                                  Text('${r.total}'),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
