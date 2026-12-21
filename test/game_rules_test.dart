import 'package:flutter_mino_dice/features/game/domain/rules/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('roundsFor', () {
    expect(GameRules.roundsFor(3), 8);
    expect(GameRules.roundsFor(4), 8);
    expect(GameRules.roundsFor(5), 7);
    expect(GameRules.roundsFor(6), 6);
    expect(() => GameRules.roundsFor(2), throwsArgumentError);
    expect(() => GameRules.roundsFor(7), throwsArgumentError);
  });

  test('score (ejemplos del README)', () {
    expect(GameRules.score(round: 5, bet: 0, result: 0), 50);
    expect(GameRules.score(round: 4, bet: 0, result: 2), -40);
    expect(GameRules.score(round: 2, bet: 2, result: 2), 40);
    expect(GameRules.score(round: 8, bet: 4, result: 5), -10);
    expect(GameRules.score(round: 8, bet: 5, result: 2), -30);
  });

  test('isValidCount', () {
    expect(GameRules.isValidCount(4, 0), isTrue);
    expect(GameRules.isValidCount(4, 4), isTrue);
    expect(GameRules.isValidCount(4, 5), isFalse);
    expect(GameRules.isValidCount(4, -1), isFalse);
  });

  test('isValidBonus', () {
    expect(GameRules.isValidBonus(0), isTrue);
    expect(GameRules.isValidBonus(15), isTrue);
    expect(GameRules.isValidBonus(35), isTrue);
    expect(GameRules.isValidBonus(-5), isFalse);
  });

  test('canGetBonus', () {
    expect(GameRules.canGetBonus(bet: 2, result: 2), isTrue);
    expect(GameRules.canGetBonus(bet: 0, result: 0), isFalse);
    expect(GameRules.canGetBonus(bet: 1, result: 0), isFalse);
  });
}
