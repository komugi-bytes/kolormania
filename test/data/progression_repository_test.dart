import 'dart:convert';

import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/data/progress_repository.dart';
import 'package:colorfun/data/shared_preferences_repositories.dart';
import 'package:colorfun/progression/progression_content.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('engagement progression contract', () {
    late ProgressRepository repository;

    setUp(() {
      repository = InMemoryProgressRepository();
    });

    test('starts at level one with empty totals', () {
      final ProgressSnapshot snapshot = repository.progressSnapshot;

      expect(snapshot.xp, 0);
      expect(snapshot.playerLevel, 1);
      expect(snapshot.xpIntoLevel, 0);
      expect(snapshot.xpForNextLevel, 250);
      expect(snapshot.completedRuns, 0);
      expect(snapshot.modeBestScores, isEmpty);
    });

    test(
      'recordProgress applies additive, maximum, and union semantics',
      () async {
        await repository.recordProgress(
          const ProgressUpdate(
            xpEarned: 275,
            completedRuns: 1,
            obstacles: 8,
            collectibles: 3,
            signatureActions: 2,
            unlockedCollectionItemIds: <String>{'red_card'},
            claimedJourneyMilestoneRewardIds: <String>{'level_2'},
            modeScores: <GameMode, int>{GameMode.classic: 12},
            personalGhostScore: 12,
            missionProgress: <String, int>{'2026-08-12:collect': 3},
            claimedMissionIds: <String>{'2026-08-11:jump'},
            achievementTiers: <String, int>{'collector': 2},
            claimedAchievementIds: <String>{'collector:1'},
          ),
        );
        final ProgressSnapshot result = await repository.recordProgress(
          const ProgressUpdate(
            xpEarned: 25,
            completedRuns: 1,
            obstacles: 4,
            collectibles: 1,
            signatureActions: 5,
            unlockedCollectionItemIds: <String>{'red_card', 'blue_card'},
            claimedJourneyMilestoneRewardIds: <String>{'level_2'},
            modeScores: <GameMode, int>{
              GameMode.classic: 9,
              GameMode.sprint: 20,
            },
            personalGhostScore: 10,
            missionProgress: <String, int>{'2026-08-12:collect': 1},
            claimedMissionIds: <String>{'2026-08-12:collect'},
            achievementTiers: <String, int>{'collector': 1, 'runner': 1},
            claimedAchievementIds: <String>{'collector:1', 'runner:1'},
          ),
        );

        expect(result.xp, 300);
        expect(result.playerLevel, 2);
        expect(result.xpIntoLevel, 50);
        expect(result.xpForNextLevel, 200);
        expect(result.completedRuns, 2);
        expect(result.totalObstacles, 12);
        expect(result.totalCollectibles, 4);
        expect(result.totalSignatureActions, 7);
        expect(result.unlockedCollectionItemIds, {'red_card', 'blue_card'});
        expect(result.claimedJourneyMilestoneRewardIds, {'level_2'});
        expect(result.bestScoreFor(GameMode.classic), 12);
        expect(result.bestScoreFor(GameMode.sprint), 20);
        expect(result.personalBestGhostScore, 12);
        expect(result.progressForMission('2026-08-12:collect'), 4);
        expect(result.claimedMissionIds, {'2026-08-12:collect'});
        expect(result.tierForAchievement('collector'), 2);
        expect(result.tierForAchievement('runner'), 1);
        expect(result.claimedAchievementIds, {'collector:1', 'runner:1'});
      },
    );

    test('negative updates and blank identifiers are ignored', () async {
      final ProgressSnapshot result = await repository.recordProgress(
        const ProgressUpdate(
          xpEarned: -1,
          completedRuns: -1,
          obstacles: -1,
          collectibles: -1,
          signatureActions: -1,
          unlockedCollectionItemIds: <String>{''},
          modeScores: <GameMode, int>{GameMode.classic: -5},
          personalGhostScore: -2,
          missionProgress: <String, int>{'': 4, 'daily:x': -2},
          achievementTiers: <String, int>{'': 2, 'runner': -1},
        ),
      );

      expect(result.xp, 0);
      expect(result.completedRuns, 0);
      expect(result.unlockedCollectionItemIds, isEmpty);
      expect(result.modeBestScores, isEmpty);
      expect(result.missionProgress, isEmpty);
      expect(result.achievementTiers, isEmpty);
    });

    test('snapshot collections cannot be mutated through getters', () async {
      final ProgressSnapshot result = await repository.recordProgress(
        const ProgressUpdate(
          unlockedCollectionItemIds: <String>{'one'},
          modeScores: <GameMode, int>{GameMode.zen: 4},
        ),
      );

      expect(
        () => result.unlockedCollectionItemIds.add('smuggled'),
        throwsUnsupportedError,
      );
      expect(
        () => result.modeBestScores[GameMode.zen] = 99,
        throwsUnsupportedError,
      );
    });

    test('player level is capped at fifty while retaining XP', () async {
      final ProgressSnapshot result = await repository.recordProgress(
        const ProgressUpdate(xpEarned: 100000),
      );

      expect(result.xp, 100000);
      expect(result.playerLevel, 50);
      expect(result.xpIntoLevel, 0);
      expect(result.xpForNextLevel, 0);
    });

    test('mission progress and claims retain only active periods', () async {
      await repository.recordProgress(
        const ProgressUpdate(
          missionProgress: <String, int>{
            '2026-08-11:daily': 2,
            '2026-W32:weekly': 3,
          },
          claimedMissionIds: <String>{'2026-08-11:daily', '2026-W32:weekly'},
        ),
      );

      final result = await repository.recordProgress(
        const ProgressUpdate(
          missionProgress: <String, int>{
            '2026-08-12:daily': 1,
            '2026-W33:weekly': 1,
          },
          claimedMissionIds: <String>{'2026-08-12:daily'},
        ),
      );

      expect(result.missionProgress, {
        '2026-08-12:daily': 1,
        '2026-W33:weekly': 1,
      });
      expect(result.claimedMissionIds, {'2026-08-12:daily'});
    });
  });

  group('SharedPreferences engagement progression', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('the atomic snapshot survives a cold restart', () async {
      ProgressRepository repository = SharedPreferencesProgressRepository();
      await repository.load();
      await repository.recordProgress(
        ProgressUpdate.run(
          mode: GameMode.precision,
          score: 32,
          xpEarned: 175,
          obstacles: 9,
          collectibles: 6,
          signatureActions: 4,
          missionProgress: const <String, int>{'2026-W33:weekly': 6},
          achievementTiers: const <String, int>{'precision': 1},
        ),
      );

      SharedPreferences.resetStatic();
      repository = SharedPreferencesProgressRepository();
      await repository.load();

      final ProgressSnapshot restored = repository.progressSnapshot;
      expect(restored.xp, 175);
      expect(restored.completedRuns, 1);
      expect(restored.totalObstacles, 9);
      expect(restored.bestScoreFor(GameMode.precision), 32);
      expect(restored.personalBestGhostScore, 32);
      expect(restored.progressForMission('2026-W33:weekly'), 6);
      expect(restored.tierForAchievement('precision'), 1);
    });

    test(
      'corrupt fields are sanitized without discarding valid fields',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          'colorfun.progression.snapshot': jsonEncode(<String, Object>{
            'xp': 520,
            'completedRuns': -4,
            'totalObstacles': 'many',
            'unlockedCollectionItemIds': <Object>['valid', '', 42],
            'modeBestScores': <String, Object>{
              'classic': 19,
              'sprint': -2,
              'removed_mode': 99,
            },
            'missionProgress': <String, Object>{
              'daily:valid': 3,
              'daily:negative': -2,
              'daily:wrong': 'three',
            },
            'achievementTiers': <String, Object>{'runner': 2, 'bad': -1},
          }),
        });

        final ProgressRepository repository =
            SharedPreferencesProgressRepository();
        await repository.load();
        final ProgressSnapshot result = repository.progressSnapshot;

        expect(result.xp, 520);
        expect(result.playerLevel, 3);
        expect(result.completedRuns, 0);
        expect(result.totalObstacles, 0);
        expect(result.unlockedCollectionItemIds, {'valid'});
        expect(result.modeBestScores, {GameMode.classic: 19});
        expect(result.missionProgress, {'daily:valid': 3});
        expect(result.achievementTiers, {'runner': 2});
      },
    );

    test('invalid snapshot JSON degrades to fresh progression', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'colorfun.progression.snapshot': '{not JSON',
      });

      final ProgressRepository repository =
          SharedPreferencesProgressRepository();
      await repository.load();

      expect(repository.progressSnapshot.xp, 0);
      expect(repository.progressSnapshot.playerLevel, 1);
    });

    test('resetAll removes engagement progress and survives restart', () async {
      ProgressRepository repository = SharedPreferencesProgressRepository();
      await repository.load();
      await repository.recordProgress(
        const ProgressUpdate(
          xpEarned: 400,
          completedRuns: 3,
          unlockedCollectionItemIds: <String>{'card'},
          claimedMissionIds: <String>{'daily:mission'},
        ),
      );

      await repository.resetAll();
      expect(repository.progressSnapshot.xp, 0);
      expect(repository.progressSnapshot.unlockedCollectionItemIds, isEmpty);

      SharedPreferences.resetStatic();
      repository = SharedPreferencesProgressRepository();
      await repository.load();
      expect(repository.progressSnapshot.xp, 0);
      expect(repository.progressSnapshot.claimedMissionIds, isEmpty);
    });
  });
}
