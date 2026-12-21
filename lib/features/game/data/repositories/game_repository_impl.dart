import '../../domain/entities/game.dart';
import '../../domain/repositories/game_repository.dart';
import '../../domain/rules/game_rules.dart';
import '../datasources/game_local_datasource.dart';

class GameRepositoryImpl implements GameRepository {
  GameRepositoryImpl(this._ds);
  final GameLocalDatasource _ds;

  Game _map(GameBundle b) => Game(
    id: b.game.id,
    createdAt: b.game.createdAt,
    finishedAt: b.game.finishedAt,
    totalRounds: b.game.totalRounds,
    currentRound: b.game.currentRound,
    status: b.game.status == 1 ? GameStatus.finished : GameStatus.inProgress,
    players: [
      for (final p in b.players) Player(id: p.id, name: p.name, seat: p.seat),
    ],
    entries: [
      for (final e in b.entries)
        RoundEntry(
          playerId: e.playerId,
          round: e.round,
          bet: e.bet,
          result: e.result,
          score: e.score,
          bonus: e.bonus,
        ),
    ],
  );

  @override
  Future<int> createGame(List<String> playerNames) =>
      _ds.insertGame(playerNames, GameRules.roundsFor(playerNames.length));

  @override
  Stream<Game?> watchGame(int id) =>
      _ds.watchGame(id).map((b) => b == null ? null : _map(b));

  @override
  Stream<List<Game>> watchGames() =>
      _ds.watchGames().map((l) => l.map(_map).toList());

  @override
  Future<void> saveBets(int gameId, int round, Map<int, int> bets) {
    for (final v in bets.values) {
      if (!GameRules.isValidCount(round, v)) {
        throw ArgumentError('Apuesta inválida: $v (ronda $round)');
      }
    }
    return _ds.upsertBets(gameId, round, bets);
  }

  @override
  Future<void> saveResults(
    int gameId,
    int round,
    Map<int, int> results, {
    Map<int, int> bonuses = const {},
  }) async {
    // Las apuestas se leen del stream actual del juego.
    final game = await watchGame(gameId).firstWhere((g) => g != null);
    final scored = <int, ({int result, int score, int bonus})>{};
    for (final e in results.entries) {
      final bet = game!.entry(e.key, round)?.bet;
      if (bet == null || !GameRules.isValidCount(round, e.value)) {
        throw ArgumentError('Resultado inválido para jugador ${e.key}');
      }
      final bonus = bonuses[e.key] ?? 0;
      if (!GameRules.isValidBonus(bonus)) {
        throw ArgumentError('Bonus inválido para jugador ${e.key}: $bonus');
      }
      if (bonus > 0 && !GameRules.canGetBonus(bet: bet, result: e.value)) {
        throw ArgumentError(
          'Bonus solo aplica si apostó más de 0 y cumplió (jugador ${e.key})',
        );
      }
      scored[e.key] = (
        result: e.value,
        score: GameRules.score(round: round, bet: bet, result: e.value) + bonus,
        bonus: bonus,
      );
    }
    await _ds.saveScores(gameId, round, scored);
  }

  @override
  Future<void> deleteGame(int id) => _ds.deleteGame(id);

  @override
  Future<void> clearHistory() => _ds.clearAll();
}
