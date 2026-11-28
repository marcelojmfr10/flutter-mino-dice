import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/game_providers.dart';
import '../widgets/count_selector.dart';
import '../widgets/scoreboard_table.dart';
import 'game_summary_screen.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key, required this.gameId});
  final int gameId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(gameProvider(gameId));
    return async.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (game) {
        if (game == null) {
          return const Scaffold(body: Center(child: Text('Partida no encontrada')));
        }
        if (game.isFinished) return GameSummaryScreen(gameId: gameId);

        final round = game.currentRound;
        final enteringResults = game.currentRoundHasBets;
        final draftProvider = roundDraftProvider(gameId, round, enteringResults);
        final draft = ref.watch(draftProvider);
        final complete = game.players.every((p) => draft.containsKey(p.id));

        Future<void> submit() async {
          final repo = ref.read(gameRepositoryProvider);
          final messenger = ScaffoldMessenger.of(context);
          final router = GoRouter.of(context);
          if (enteringResults) {
            await repo.saveResults(gameId, round, draft);
            // Vuelve a apuestas para la siguiente ronda (o al resumen si terminó).
            router.go('/game/$gameId');
          } else {
            await repo.saveBets(gameId, round, draft);
            router.go('/game/$gameId/results');
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Apuestas guardadas. Ahora ingresa los resultados.'),
                ),
              );
          }
        }

        return Scaffold(
          appBar: AppBar(
            leading: BackButton(onPressed: () => context.go('/')),
            title: Text(
              'Ronda $round de ${game.totalRounds} · '
              '${enteringResults ? 'Resultados' : 'Apuestas'}',
            ),
            backgroundColor: enteringResults
                ? Theme.of(context).colorScheme.tertiaryContainer
                : null,
          ),
          body: ListView(
            // Nueva key al cambiar de fase: reinicia el scroll al inicio.
            key: ValueKey('$round-$enteringResults'),
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                enteringResults ? 'Resultados (bazas ganadas)' : 'Apuestas',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (final p in game.players)
                CountSelector(
                  playerName: p.name,
                  max: round,
                  value: draft[p.id],
                  hint: enteringResults
                      ? 'Apostó ${game.entry(p.id, round)!.bet}'
                      : 'Total: ${game.totalFor(p.id)}',
                  onChanged: (v) =>
                      ref.read(draftProvider.notifier).set(p.id, v),
                ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: complete ? submit : null,
                child: Text(
                  enteringResults
                      ? (round >= game.totalRounds
                            ? 'Finalizar partida'
                            : 'Guardar resultados')
                      : 'Guardar apuestas',
                ),
              ),
              const SizedBox(height: 24),
              ExpansionTile(
                title: const Text('Puntajes acumulados'),
                initiallyExpanded: round > 1,
                children: [ScoreboardTable(game: game)],
              ),
            ],
          ),
        );
      },
    );
  }
}
