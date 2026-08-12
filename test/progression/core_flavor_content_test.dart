import 'package:colorfun/app/game_variant.dart';
import 'package:colorfun/progression/content/core_flavor_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const variants = [
    GameVariant.colorFun,
    GameVariant.fruitFun,
    GameVariant.shapeFun,
  ];

  test('exports content for each core flavor only', () {
    expect(coreFlavorProgressionContent.keys, unorderedEquals(variants));
    for (final variant in variants) {
      expect(coreProgressionContentFor(variant)?.variant, variant);
    }
    expect(coreProgressionContentFor(GameVariant.spaceFun), isNull);
  });

  test('each flavor has the complete progression structure', () {
    for (final variant in variants) {
      final content = coreFlavorProgressionContent[variant]!;
      expect(content.milestones, hasLength(10));
      expect(content.milestones.first.level, greaterThanOrEqualTo(2));
      expect(content.milestones.last.level, 30);
      expect(
        _strictlyIncreasing(content.milestones.map((item) => item.level)),
        isTrue,
      );

      expect(content.collection, hasLength(12));
      expect(
        _nonDecreasing(content.collection.map((item) => item.unlockLevel)),
        isTrue,
      );
      expect(
        content.collection.every((item) => item.symbol.isNotEmpty),
        isTrue,
      );

      expect(content.dailyMissions, hasLength(3));
      expect(
        content.dailyMissions.every(
          (mission) => mission.target > 0 && mission.xpReward > 0,
        ),
        isTrue,
      );
      expect(content.weeklyMission.target, greaterThan(0));
      expect(content.weeklyMission.xpReward, greaterThan(0));

      expect(content.achievements, hasLength(3));
      for (final achievement in content.achievements) {
        expect(achievement.thresholds, hasLength(3));
        expect(_strictlyIncreasing(achievement.thresholds), isTrue);
      }
    }
  });

  test('all durable IDs are unique and flavor-prefixed', () {
    final allIds = <String>[];
    for (final variant in variants) {
      final content = coreFlavorProgressionContent[variant]!;
      final prefix = '${variant.config.id}_';
      final ids = [
        ...content.milestones.map((item) => item.rewardId),
        ...content.collection.map((item) => item.id),
        ...content.dailyMissions.map((item) => item.id),
        content.weeklyMission.id,
        ...content.achievements.map((item) => item.id),
      ];
      expect(ids.every((id) => id.startsWith(prefix)), isTrue);
      allIds.addAll(ids);
    }
    expect(allIds.toSet(), hasLength(allIds.length));
  });
}

bool _strictlyIncreasing(Iterable<int> values) {
  final list = values.toList();
  return List.generate(
    list.length - 1,
    (index) => list[index] < list[index + 1],
  ).every((value) => value);
}

bool _nonDecreasing(Iterable<int> values) {
  final list = values.toList();
  return List.generate(
    list.length - 1,
    (index) => list[index] <= list[index + 1],
  ).every((value) => value);
}
