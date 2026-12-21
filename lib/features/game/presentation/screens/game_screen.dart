import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/rules/game_rules.dart';
import '../providers/game_providers.dart';
import '../widgets/bonus_selector.dart';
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
          return const Scaffold(
            body: Center(child: Text('Partida no encontrada')),
          );
        }
        if (game.isFinished) return GameSummaryScreen(gameId: gameId);

        final round = game.currentRound;
        final enteringResults = game.currentRoundHasBets;
        final draftProvider = roundDraftProvider(
          gameId,
          round,
          enteringResults,
        );
        final draft = ref.watch(draftProvider);
        final bonusProvider = roundBonusProvider(gameId, round);
        final bonuses = enteringResults
            ? ref.watch(bonusProvider)
            : const <int, int>{};
        final complete = game.players.every((p) => draft.containsKey(p.id));

        // Bonus solo para quien apostó más de 0 y cumplió.
        bool eligible(int playerId) {
          final result = draft[playerId];
          final bet = game.entry(playerId, round)?.bet;
          return result != null &&
              bet != null &&
              GameRules.canGetBonus(bet: bet, result: result);
        }

        Future<void> submit() async {
          final repo = ref.read(gameRepositoryProvider);
          final messenger = ScaffoldMessenger.of(context);
          if (enteringResults) {
            // El stream refresca: siguiente ronda o resumen si terminó.
            await repo.saveResults(
              gameId,
              round,
              draft,
              bonuses: {
                for (final e in bonuses.entries)
                  if (eligible(e.key)) e.key: e.value,
              },
            );
          } else {
            await repo.saveBets(gameId, round, draft);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text(
                    'Apuestas guardadas. Ahora ingresa los resultados.',
                  ),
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
                  onChanged: (v) {
                    ref.read(draftProvider.notifier).set(p.id, v);
                    final bet = game.entry(p.id, round)?.bet;
                    if (enteringResults &&
                        (bet == null ||
                            !GameRules.canGetBonus(bet: bet, result: v))) {
                      ref.read(bonusProvider.notifier).clear(p.id);
                    }
                  },
                  extra: enteringResults
                      ? BonusSelector(
                          // Reinicia el campo al cambiar la elegibilidad.
                          key: ValueKey(
                            'bonus-$round-${p.id}-${eligible(p.id)}',
                          ),
                          enabled: eligible(p.id),
                          value: eligible(p.id) ? bonuses[p.id] ?? 0 : 0,
                          onChanged: (v) =>
                              ref.read(bonusProvider.notifier).set(p.id, v),
                        )
                      : null,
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
