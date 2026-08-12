import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/data/progress_snapshot.dart';
import 'package:colorfun/progression/progression_catalog.dart';
import 'package:colorfun/progression/progression_content.dart';
import 'package:colorfun/progression/progression_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('run awards XP, stats, collection items and journey rewards', () {
    final result = evaluateRunProgress(
      before: ProgressSnapshot.initial,
      content: progressionContentFor(GameVariant.colorFun),
      run: RunProgressInput(
        mode: GameMode.classic,
        score: 80,
        obstacles: 80,
        collectibles: 12,
        signatureActions: 8,
        now: DateTime(2026, 8, 12),
      ),
    );
    expect(result.xpEarned, greaterThan(250));
    expect(result.update.completedRuns, 1);
    expect(result.newCollectionItemIds, isNotEmpty);
    expect(result.newJourneyRewardIds, isNotEmpty);
  });

  test('completed mission cannot pay its XP twice', () {
    final content = progressionContentFor(GameVariant.fruitFun);
    final mission = content.dailyMissions.first;
    final date = DateTime(2026, 8, 12);
    final key = '${dailyPeriodKey(date)}:${mission.id}';
    final before = ProgressSnapshot(
      missionProgress: {key: mission.target},
      claimedMissionIds: {key},
    );
    final result = evaluateRunProgress(
      before: before,
      content: content,
      run: RunProgressInput(
        mode: GameMode.classic,
        score: 1,
        obstacles: 1,
        collectibles: 1,
        signatureActions: 0,
        now: date,
      ),
    );
    expect(result.completedMissionIds, isNot(contains(key)));
  });

  test('rotating targets are deterministic and stay near authored balance', () {
    final mission =
        progressionContentFor(GameVariant.spaceFun).dailyMissions.first;
    final date = DateTime(2026, 8, 12);
    final target = rotatingMissionTarget(mission, date);
    expect(rotatingMissionTarget(mission, date), target);
    expect(
      target,
      inInclusiveRange(
        (mission.target * .9).round(),
        (mission.target * 1.1).round(),
      ),
    );
  });

  test('collection discoveries depend on play statistics, not XP level', () {
    final content = progressionContentFor(GameVariant.colorFun);
    final collectibleItem = content.collection[1];
    final levelOnly = evaluateRunProgress(
      before: ProgressSnapshot(xp: 100000),
      content: content,
      run: RunProgressInput(
        mode: GameMode.classic,
        score: 0,
        completedRuns: 0,
        baseXp: 0,
        obstacles: 0,
        collectibles: 0,
        signatureActions: 0,
        now: DateTime(2026, 8, 12),
      ),
    );
    expect(levelOnly.newCollectionItemIds, isNot(contains(collectibleItem.id)));

    final statDriven = evaluateRunProgress(
      before: ProgressSnapshot.initial,
      content: content,
      run: RunProgressInput(
        mode: GameMode.classic,
        score: 1,
        obstacles: 1,
        collectibles: 100,
        signatureActions: 0,
        now: DateTime(2026, 8, 12),
      ),
    );
    expect(statDriven.newCollectionItemIds, contains(collectibleItem.id));
  });
}
