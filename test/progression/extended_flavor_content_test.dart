import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/progression/content/extended_flavor_content.dart';
import 'package:colorfun/progression/progression_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const extendedVariants = {
    GameVariant.candyFun,
    GameVariant.animalFun,
    GameVariant.gemFun,
    GameVariant.spaceFun,
  };

  group('extended flavor progression content', () {
    test('exports content for exactly the four extended flavors', () {
      expect(
        extendedFlavorProgressionContents.keys,
        unorderedEquals(extendedVariants),
      );

      for (final variant in extendedVariants) {
        final content = extendedProgressionContentFor(variant);
        expect(content, isNotNull);
        expect(content!.variant, variant);
      }

      expect(extendedProgressionContentFor(GameVariant.colorFun), isNull);
      expect(extendedProgressionContentFor(GameVariant.fruitFun), isNull);
      expect(extendedProgressionContentFor(GameVariant.shapeFun), isNull);
    });

    test('each journey has ten ordered milestones spanning levels 2 to 30', () {
      const expectedLevels = [2, 4, 7, 10, 13, 16, 20, 23, 26, 30];

      for (final content in extendedFlavorProgressionContents.values) {
        expect(content.milestones, hasLength(10));
        expect(
          content.milestones.map((milestone) => milestone.level),
          expectedLevels,
          reason: content.variant.id,
        );
        expect(content.journeyName, isNotEmpty);
      }
    });

    test('each collection has twelve named items and progressive unlocks', () {
      for (final content in extendedFlavorProgressionContents.values) {
        expect(content.collection, hasLength(12));
        expect(content.collection.first.unlockLevel, 1);
        expect(content.collection.last.unlockLevel, 30);

        final levels = content.collection
            .map((item) => item.unlockLevel)
            .toList(growable: false);
        expect(levels, orderedEquals([...levels]..sort()));
        for (final item in content.collection) {
          expect(item.name, isNotEmpty);
          expect(item.symbol, isNotEmpty);
          expect(item.unlockLevel, inInclusiveRange(1, 30));
        }
      }
    });

    test('daily missions provide easy, skill, and signature goals', () {
      for (final content in extendedFlavorProgressionContents.values) {
        final prefix = content.variant.id;
        expect(content.dailyMissions, hasLength(3));
        expect(content.dailyMissions[0].id, contains('$prefix.daily.easy.'));
        expect(content.dailyMissions[1].id, contains('$prefix.daily.skill.'));
        expect(
          content.dailyMissions[2].id,
          contains('$prefix.daily.signature.'),
        );
        expect(content.dailyMissions.map((mission) => mission.metric), [
          ProgressMetric.completedRuns,
          ProgressMetric.obstacles,
          ProgressMetric.signatureActions,
        ]);

        for (final mission in [
          ...content.dailyMissions,
          content.weeklyMission,
        ]) {
          expect(mission.target, greaterThan(0));
          expect(mission.xpReward, greaterThan(0));
          expect(mission.title, isNotEmpty);
        }
      }
    });

    test('each flavor defines one feasible weekly collection mission', () {
      for (final content in extendedFlavorProgressionContents.values) {
        expect(
          content.weeklyMission.id,
          startsWith('${content.variant.id}.weekly.'),
        );
        expect(content.weeklyMission.metric, ProgressMetric.collectibles);
        expect(content.weeklyMission.target, inInclusiveRange(1, 100));
      }
    });

    test('each flavor defines three bronze, silver, and gold achievements', () {
      for (final content in extendedFlavorProgressionContents.values) {
        expect(content.achievements, hasLength(3));
        for (final achievement in content.achievements) {
          expect(achievement.thresholds, hasLength(3));
          expect(
            achievement.thresholds,
            orderedEquals([...achievement.thresholds]..sort()),
          );
          expect(achievement.thresholds.toSet(), hasLength(3));
          expect(achievement.thresholds.first, greaterThan(0));
        }
      }
    });

    test(
      'all authored identifiers are globally unique and flavor-prefixed',
      () {
        final ids = <String>[];

        for (final content in extendedFlavorProgressionContents.values) {
          final flavorPrefix = '${content.variant.id}.';
          final flavorIds = [
            ...content.milestones.map((milestone) => milestone.rewardId),
            ...content.collection.map((item) => item.id),
            ...content.dailyMissions.map((mission) => mission.id),
            content.weeklyMission.id,
            ...content.achievements.map((achievement) => achievement.id),
          ];
          expect(
            flavorIds.every((id) => id.startsWith(flavorPrefix)),
            isTrue,
            reason: content.variant.id,
          );
          ids.addAll(flavorIds);
        }

        expect(ids.toSet(), hasLength(ids.length));
      },
    );
  });
}
