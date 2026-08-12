import 'package:colorfun/logic/daily_challenge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the same local calendar day always produces the same challenge', () {
    final morning = DailyChallenge.forDate(DateTime(2026, 8, 12, 8));
    final evening = DailyChallenge.forDate(DateTime(2026, 8, 12, 23, 59));

    expect(morning.id, '2026-08-12');
    expect(evening.seed, morning.seed);
    expect(evening.targetScore, morning.targetScore);
    expect(morning.targetScore, inInclusiveRange(20, 30));
    expect(evening.targetHarvest, morning.targetHarvest);
    expect(morning.targetHarvest, inInclusiveRange(10, 16));
    expect(evening.targetPrecision, morning.targetPrecision);
    expect(morning.targetPrecision, inInclusiveRange(6, 10));
    expect(evening.targetRushClears, morning.targetRushClears);
    expect(morning.targetRushClears, inInclusiveRange(5, 9));
    expect(evening.targetShields, morning.targetShields);
    expect(morning.targetShields, inInclusiveRange(2, 4));
    expect(evening.targetCrowns, morning.targetCrowns);
    expect(morning.targetCrowns, inInclusiveRange(2, 4));
    expect(evening.targetOrbits, morning.targetOrbits);
    expect(morning.targetOrbits, inInclusiveRange(2, 4));
  });

  test('adjacent days produce different courses', () {
    final today = DailyChallenge.forDate(DateTime(2026, 8, 12));
    final tomorrow = DailyChallenge.forDate(DateTime(2026, 8, 13));

    expect(tomorrow.id, isNot(today.id));
    expect(tomorrow.seed, isNot(today.seed));
  });
}
