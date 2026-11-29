import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/game_providers.dart';
import '../widgets/scoreboard_table.dart';

class GameSummaryScreen extends ConsumerWidget {
  const GameSummaryScreen({super.key, required this.gameId});
  final int gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider(gameId)).value;
    if (game == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ranking = game.ranking;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topScore = ranking.first.total;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: Text(game.isFinished ? 'Resumen final' : 'Resumen'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (game.isFinished)
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(Icons.emoji_events, size: 48, color: scheme.primary),
                    const SizedBox(height: 8),
                    Text(
                      [
                        for (final r in ranking)
                          if (r.total == topScore) r.player.name,
                      ].join(' · '),
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    Text('$topScore puntos', style: textTheme.titleMedium),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          for (var i = 0; i < ranking.length; i++)
            ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(ranking[i].player.name),
              trailing: Text(
                '${ranking[i].total}',
                style: textTheme.titleLarge?.copyWith(
                  color: ranking[i].total < 0 ? scheme.error : null,
                ),
              ),
            ),
          const Divider(height: 32),
          Text('Detalle por ronda', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          ScoreboardTable(game: game, showBets: true),
          const SizedBox(height: 24),
          if (!game.isFinished)
            FilledButton(
              onPressed: () => context.go('/game/$gameId'),
              child: const Text('Continuar partida'),
            ),
          if (game.isFinished)
            FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Inicio'),
            ),
        ],
      ),
    );
  }
}
