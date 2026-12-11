import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/database_provider.dart';
import '../../data/datasources/game_local_datasource.dart';
import '../../data/repositories/game_repository_impl.dart';
import '../../domain/entities/game.dart';
import '../../domain/repositories/game_repository.dart';
import '../../domain/rules/game_rules.dart';

part 'game_providers.g.dart';

@Riverpod(keepAlive: true)
GameRepository gameRepository(Ref ref) =>
    GameRepositoryImpl(GameLocalDatasource(ref.watch(appDatabaseProvider)));

@riverpod
Stream<Game?> game(Ref ref, int id) =>
    ref.watch(gameRepositoryProvider).watchGame(id);

@riverpod
Stream<List<Game>> games(Ref ref) =>
    ref.watch(gameRepositoryProvider).watchGames();

/// Nombres de jugadores del formulario "nueva partida".
@riverpod
class NewGameForm extends _$NewGameForm {
  @override
  List<String> build() => List.filled(GameRules.minPlayers, '');

  void setName(int i, String v) {
    final next = [...state];
    next[i] = v;
    state = next;
  }

  void add() {
    if (state.length < GameRules.maxPlayers) state = [...state, ''];
  }

  void remove(int i) {
    if (state.length > GameRules.minPlayers) {
      state = [...state]..removeAt(i);
    }
  }

  bool get isValid =>
      state.every((n) => n.trim().isNotEmpty) &&
      state.map((n) => n.trim().toLowerCase()).toSet().length == state.length;

  Future<int> create() => ref.read(gameRepositoryProvider).createGame([
    for (final n in state) n.trim(),
  ]);
}

/// Borrador de apuestas/resultados de la ronda actual (playerId → valor).
@riverpod
class RoundDraft extends _$RoundDraft {
  @override
  Map<int, int> build(int gameId, int round, bool results) => {};

  void set(int playerId, int value) => state = {...state, playerId: value};
}

/// Borrador de bonus por combinación de dados de la ronda (playerId → puntos).
@riverpod
class RoundBonus extends _$RoundBonus {
  @override
  Map<int, int> build(int gameId, int round) => {};

  void set(int playerId, int value) =>
      state = {...state, playerId: value < 0 ? 0 : value};

  void clear(int playerId) => state = {...state}..remove(playerId);
}
