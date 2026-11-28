import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../game/presentation/providers/game_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final inProgress = ref.watch(gamesProvider).value
            ?.where((g) => !g.isFinished)
            .toList() ??
        [];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Icon(Icons.casino, size: 72, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              'Mino Dice',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => context.push('/new'),
              icon: const Icon(Icons.add),
              label: const Text('Nueva partida'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => context.push('/history'),
              icon: const Icon(Icons.history),
              label: const Text('Historial'),
            ),
            if (inProgress.isNotEmpty) ...[
              const SizedBox(height: 32),
              Text(
                'Partidas en curso',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final g in inProgress)
                Card(
                  child: ListTile(
                    title: Text(g.players.map((p) => p.name).join(', ')),
                    subtitle: Text('Ronda ${g.currentRound} de ${g.totalRounds}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/game/${g.id}'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
