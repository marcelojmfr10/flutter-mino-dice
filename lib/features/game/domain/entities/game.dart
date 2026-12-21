enum GameStatus { inProgress, finished }

class Player {
  const Player({required this.id, required this.name, required this.seat});
  final int id;
  final String name;
  final int seat;
}

class RoundEntry {
  const RoundEntry({
    required this.playerId,
    required this.round,
    required this.bet,
    this.result,
    this.score,
    this.bonus = 0,
  });
  final int playerId;
  final int round;
  final int bet;
  final int? result;
  final int? score;

  /// Puntos extra por combinación de dados, incluidos en [score].
  final int bonus;

  bool get isScored => score != null;
}

class Game {
  const Game({
    required this.id,
    required this.createdAt,
    required this.totalRounds,
    required this.currentRound,
    required this.status,
    required this.players,
    required this.entries,
    this.finishedAt,
  });

  final int id;
  final DateTime createdAt;
  final DateTime? finishedAt;
  final int totalRounds;
  final int currentRound;
  final GameStatus status;
  final List<Player> players;
  final List<RoundEntry> entries;

  bool get isFinished => status == GameStatus.finished;

  RoundEntry? entry(int playerId, int round) {
    for (final e in entries) {
      if (e.playerId == playerId && e.round == round) return e;
    }
    return null;
  }

  /// Puntaje total de un jugador hasta la ronda [upTo] (inclusive).
  int totalFor(int playerId, {int? upTo}) => entries
      .where((e) => e.playerId == playerId && (upTo == null || e.round <= upTo))
      .fold(0, (sum, e) => sum + (e.score ?? 0));

  /// Jugadores ordenados por puntaje total descendente.
  List<({Player player, int total})> get ranking {
    final list = [for (final p in players) (player: p, total: totalFor(p.id))];
    list.sort((a, b) => b.total.compareTo(a.total));
    return list;
  }

  /// Ronda con apuestas ya registradas pero sin resultados.
  bool get currentRoundHasBets =>
      players.isNotEmpty &&
      players.every((p) => entry(p.id, currentRound) != null);
}
