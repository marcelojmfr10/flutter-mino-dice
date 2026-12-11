import 'package:flutter/material.dart';

import '../../domain/entities/game.dart';

/// Tabla ronda × jugador: puntaje de la ronda y acumulado.
class ScoreboardTable extends StatelessWidget {
  const ScoreboardTable({super.key, required this.game, this.showBets = false});
  final Game game;

  /// Muestra apuesta y resultado de cada jugador en la ronda.
  final bool showBets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scoredRounds = [
      for (var r = 1; r <= game.totalRounds; r++)
        if (game.players.any((p) => game.entry(p.id, r)?.isScored ?? false)) r,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        dataRowMinHeight: 48,
        dataRowMaxHeight: showBets ? 80 : 64,
        columns: [
          const DataColumn(label: Text('Ronda')),
          for (final p in game.players)
            DataColumn(label: Text(p.name), numeric: true),
        ],
        rows: [
          for (final r in scoredRounds)
            DataRow(
              cells: [
                DataCell(Text('$r')),
                for (final p in game.players)
                  DataCell(
                    _ScoreCell(
                      score: game.entry(p.id, r)?.score,
                      total: game.totalFor(p.id, upTo: r),
                      bet: showBets ? game.entry(p.id, r)?.bet : null,
                      result: showBets ? game.entry(p.id, r)?.result : null,
                      bonus: game.entry(p.id, r)?.bonus ?? 0,
                    ),
                  ),
              ],
            ),
          DataRow(
            color: WidgetStatePropertyAll(theme.colorScheme.primaryContainer),
            cells: [
              const DataCell(
                Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              for (final p in game.players)
                DataCell(
                  Text(
                    '${game.totalFor(p.id)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ScoreCell extends StatelessWidget {
  const _ScoreCell({
    required this.score,
    required this.total,
    this.bet,
    this.result,
    this.bonus = 0,
  });
  final int? score;
  final int total;
  final int? bet;
  final int? result;
  final int bonus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = score ?? 0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (bet != null)
          Text(
            'Apostó $bet · Hizo ${result ?? '-'}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        if (bonus > 0)
          Text(
            'Bonus +$bonus',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.tertiary),
          ),
        Text(
          s > 0 ? '+$s' : '$s',
          style: TextStyle(
            color: s < 0 ? scheme.error : scheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text('= $total', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
