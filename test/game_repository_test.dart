import 'package:drift/native.dart';
import 'package:flutter_mino_dice/core/database/app_database.dart';
import 'package:flutter_mino_dice/features/game/data/datasources/game_local_datasource.dart';
import 'package:flutter_mino_dice/features/game/data/repositories/game_repository_impl.dart';
import 'package:flutter_mino_dice/features/game/domain/entities/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late GameRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = GameRepositoryImpl(GameLocalDatasource(db));
  });
  tearDown(() => db.close());

  test('partida completa de 3 jugadores, acumulados y limpieza', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    var game = (await repo.watchGame(id).first)!;
    expect(game.totalRounds, 8);
    final ids = game.players.map((p) => p.id).toList();

    for (var r = 1; r <= 8; r++) {
      await repo.saveBets(id, r, {for (final p in ids) p: 0});
      game = (await repo.watchGame(id).first)!;
      expect(game.currentRoundHasBets, isTrue);
      await repo.saveResults(id, r, {for (final p in ids) p: 0});
      game = (await repo.watchGame(id).first)!;
    }

    // 10 * (1+2+...+8) = 360
    expect(game.isFinished, isTrue);
    expect(game.totalFor(ids.first), 360);
    expect(game.ranking.length, 3);

    await repo.clearHistory();
    expect(await repo.watchGames().first, isEmpty);
    expect(await db.select(db.roundEntries).get(), isEmpty);
    expect(await db.select(db.playersTable).get(), isEmpty);
  });

  test('watchGame reemite al guardar apuestas', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    final stream = repo.watchGame(id);
    final first = (await stream.first)!;
    final expectation = expectLater(
      stream,
      emitsThrough(predicate<Game?>((g) => g != null && g.currentRoundHasBets)),
    );
    await repo.saveBets(id, 1, {for (final p in first.players) p.id: 0});
    await expectation;
  });

  test('bonus por combinación suma al puntaje de la ronda', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    var game = (await repo.watchGame(id).first)!;
    final ids = game.players.map((p) => p.id).toList();

    await repo.saveBets(id, 1, {for (final p in ids) p: 1});
    await repo.saveResults(
      id,
      1,
      {ids[0]: 1, ids[1]: 0, ids[2]: 1},
      bonuses: {ids[0]: 25},
    );
    game = (await repo.watchGame(id).first)!;

    // A: 20 + 25, B: -10 sin bonus, C: 20 sin bonus.
    expect(game.entry(ids[0], 1)!.bonus, 25);
    expect(game.totalFor(ids[0]), 45);
    expect(game.totalFor(ids[1]), -10);
    expect(game.entry(ids[2], 1)!.bonus, 0);
    expect(game.totalFor(ids[2]), 20);
  });

  test('rechaza bonus a quien no cumplió su apuesta', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    final game = (await repo.watchGame(id).first)!;
    final ids = game.players.map((p) => p.id).toList();
    await repo.saveBets(id, 1, {for (final p in ids) p: 1});
    expect(
      () => repo.saveResults(
        id,
        1,
        {for (final p in ids) p: 0},
        bonuses: {ids.first: 20},
      ),
      throwsArgumentError,
    );
  });

  test('rechaza bonus a quien apostó 0', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    final game = (await repo.watchGame(id).first)!;
    final ids = game.players.map((p) => p.id).toList();
    await repo.saveBets(id, 1, {for (final p in ids) p: 0});
    expect(
      () => repo.saveResults(
        id,
        1,
        {for (final p in ids) p: 0},
        bonuses: {ids.first: 20},
      ),
      throwsArgumentError,
    );
  });

  test('rechaza bonus inválido', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    final game = (await repo.watchGame(id).first)!;
    final ids = game.players.map((p) => p.id).toList();
    await repo.saveBets(id, 1, {for (final p in ids) p: 0});
    expect(
      () => repo.saveResults(
        id,
        1,
        {for (final p in ids) p: 0},
        bonuses: {ids.first: -5},
      ),
      throwsArgumentError,
    );
  });

  test('rechaza apuesta fuera de rango', () async {
    final id = await repo.createGame(['A', 'B', 'C']);
    final game = (await repo.watchGame(id).first)!;
    expect(
      () => repo.saveBets(id, 1, {game.players.first.id: 2}),
      throwsArgumentError,
    );
  });
}
