import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

typedef GameBundle = ({
  GameRow game,
  List<PlayerRow> players,
  List<RoundEntryRow> entries,
});

class GameLocalDatasource {
  GameLocalDatasource(this._db);
  final AppDatabase _db;

  Future<int> insertGame(List<String> names, int totalRounds) {
    return _db.transaction(() async {
      final gameId = await _db
          .into(_db.games)
          .insert(
            GamesCompanion.insert(
              createdAt: DateTime.now(),
              totalRounds: totalRounds,
            ),
          );
      for (var i = 0; i < names.length; i++) {
        await _db
            .into(_db.playersTable)
            .insert(
              PlayersTableCompanion.insert(
                gameId: gameId,
                name: names[i],
                seat: i,
              ),
            );
      }
      return gameId;
    });
  }

  Stream<GameBundle?> watchGame(int id) {
    final gameQ = _db.select(_db.games)..where((g) => g.id.equals(id));
    // Reemite al cambiar games, players o entries (guardar apuestas solo
    // escribe en roundEntries).
    final trigger = _db
        .customSelect(
          'SELECT 1',
          readsFrom: {_db.games, _db.playersTable, _db.roundEntries},
        )
        .watch();
    return trigger.asyncMap((_) async {
      final game = await gameQ.getSingleOrNull();
      if (game == null) return null;
      return _bundle(game);
    }).asBroadcastStream();
  }

  /// Reemite al cambiar games, players o entries.
  Stream<List<GameBundle>> watchGames() {
    final gamesQ = _db.select(_db.games)
      ..orderBy([(g) => OrderingTerm.desc(g.createdAt)]);
    final trigger = _db
        .customSelect(
          'SELECT 1',
          readsFrom: {_db.games, _db.playersTable, _db.roundEntries},
        )
        .watch();
    return trigger.asyncMap((_) async {
      final games = await gamesQ.get();
      return [for (final g in games) await _bundle(g)];
    });
  }

  Future<GameBundle> _bundle(GameRow game) async {
    final players =
        await (_db.select(_db.playersTable)
              ..where((p) => p.gameId.equals(game.id))
              ..orderBy([(p) => OrderingTerm.asc(p.seat)]))
            .get();
    final entries = await (_db.select(
      _db.roundEntries,
    )..where((e) => e.gameId.equals(game.id))).get();
    return (game: game, players: players, entries: entries);
  }

  Future<void> upsertBets(int gameId, int round, Map<int, int> bets) {
    return _db.transaction(() async {
      for (final e in bets.entries) {
        await _db
            .into(_db.roundEntries)
            .insert(
              RoundEntriesCompanion.insert(
                gameId: gameId,
                playerId: e.key,
                round: round,
                bet: e.value,
              ),
              onConflict: DoUpdate(
                (_) => RoundEntriesCompanion(
                  bet: Value(e.value),
                  result: const Value(null),
                  score: const Value(null),
                  bonus: const Value(0),
                ),
                target: [
                  _db.roundEntries.gameId,
                  _db.roundEntries.playerId,
                  _db.roundEntries.round,
                ],
              ),
            );
      }
    });
  }

  /// [scored]: playerId → (result, score, bonus). Avanza ronda o finaliza.
  Future<void> saveScores(
    int gameId,
    int round,
    Map<int, ({int result, int score, int bonus})> scored,
  ) {
    return _db.transaction(() async {
      for (final e in scored.entries) {
        await (_db.update(_db.roundEntries)..where(
              (t) =>
                  t.gameId.equals(gameId) &
                  t.playerId.equals(e.key) &
                  t.round.equals(round),
            ))
            .write(
              RoundEntriesCompanion(
                result: Value(e.value.result),
                score: Value(e.value.score),
                bonus: Value(e.value.bonus),
              ),
            );
      }
      final game = await (_db.select(
        _db.games,
      )..where((g) => g.id.equals(gameId))).getSingle();
      final finished = round >= game.totalRounds;
      await (_db.update(_db.games)..where((g) => g.id.equals(gameId))).write(
        GamesCompanion(
          currentRound: Value(finished ? round : round + 1),
          status: Value(finished ? 1 : 0),
          finishedAt: Value(finished ? DateTime.now() : null),
        ),
      );
    });
  }

  Future<void> deleteGame(int id) =>
      (_db.delete(_db.games)..where((g) => g.id.equals(id))).go();

  Future<void> clearAll() => _db.clearAll();
}
