class GameRules {
  GameRules._();

  static const minPlayers = 3;
  static const maxPlayers = 6;

  /// 3-4 jugadores → 8 rondas, 5 → 7, 6 → 6.
  static int roundsFor(int players) {
    if (players < minPlayers || players > maxPlayers) {
      throw ArgumentError.value(players, 'players', 'Debe ser de 3 a 6');
    }
    return switch (players) {
      3 || 4 => 8,
      5 => 7,
      _ => 6,
    };
  }

  /// Apuesta/resultado válidos: 0..ronda.
  static bool isValidCount(int round, int value) =>
      value >= 0 && value <= round;

  static int score({
    required int round,
    required int bet,
    required int result,
  }) {
    if (bet == 0) return result == 0 ? 10 * round : -10 * round;
    return result == bet ? 20 * bet : -10 * (bet - result).abs();
  }
}
