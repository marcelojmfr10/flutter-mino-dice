import '../entities/game.dart';

abstract class GameRepository {
  Future<int> createGame(List<String> playerNames);
  Stream<Game?> watchGame(int id);
  Stream<List<Game>> watchGames();

  /// [bets]: playerId → apuesta.
  Future<void> saveBets(int gameId, int round, Map<int, int> bets);

  /// [results]: playerId → resultado. Calcula puntajes y avanza la ronda.
  Future<void> saveResults(int gameId, int round, Map<int, int> results);

  Future<void> deleteGame(int id);
  Future<void> clearHistory();
}
