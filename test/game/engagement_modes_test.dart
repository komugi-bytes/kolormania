import 'dart:async';
import 'dart:math';

import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/ad_service.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/data/progress_snapshot.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/game_phase.dart';
import 'package:colorfun/logic/constants.dart';
import 'package:colorfun/logic/difficulty.dart';
import 'package:colorfun/progression/progression_content.dart';
import 'package:flame/game.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<(ColorSwitchGame, InMemoryProgressRepository)> boot(
    WidgetTester tester, {
    int xp = 0,
    InMemoryProgressRepository? repository,
  }) async {
    final progress =
        repository ??
        InMemoryProgressRepository(progressSnapshot: ProgressSnapshot(xp: xp));
    final game = ColorSwitchGame(
      audio: const NullAudioController(),
      progress: progress,
      settings: InMemorySettingsRepository(hasSeenTutorial: true),
      ads: const StubAdService(),
      director: const _FarAwayDirector(),
      rng: Random(12),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GameWidget<ColorSwitchGame>(game: game),
      ),
    );
    await tester.pump();
    return (game, progress);
  }

  testWidgets('journey levels unlock modes progressively', (tester) async {
    final (newGame, _) = await boot(tester);
    expect(newGame.isModeUnlocked(GameMode.classic), isTrue);
    expect(newGame.isModeUnlocked(GameMode.sprint), isFalse);

    final (experiencedGame, _) = await boot(tester, xp: 2750);
    expect(experiencedGame.isModeUnlocked(GameMode.oneLife), isTrue);
  });

  testWidgets('sprint ends when its sixty-second clock expires', (
    tester,
  ) async {
    final (game, _) = await boot(tester, xp: 500);
    game.startMode(GameMode.sprint);
    game.handleTap();
    expect(game.phase, GamePhase.playing);

    game.updateTree(60.1);
    expect(game.sprintSecondsRemaining.value, 0);
    expect(game.phase, GamePhase.dead);
  });

  testWidgets('one-life mode refuses rewarded revives', (tester) async {
    final (game, _) = await boot(tester, xp: 2750);
    game.startMode(GameMode.oneLife);
    game.handleTap();
    game.reportDeath();
    expect(await game.revive(), isFalse);
  });

  testWidgets('a completed run banks XP, totals and its mode score', (
    tester,
  ) async {
    final (game, progress) = await boot(tester);
    game.startRun();
    game.handleTap();
    game.addScore(perfect: true);
    game.addStar();
    game.reportDeath();
    await tester.pump();
    await tester.pump();

    final snapshot = progress.progressSnapshot;
    expect(snapshot.completedRuns, 1);
    expect(snapshot.xp, greaterThan(0));
    expect(snapshot.totalObstacles, 1);
    expect(snapshot.totalCollectibles, 1);
    expect(snapshot.bestScoreFor(GameMode.classic), game.score.value);
  });

  testWidgets('main play returns to classic after selecting another mode', (
    tester,
  ) async {
    final (game, _) = await boot(tester, xp: 500);
    game.startMode(GameMode.sprint);
    expect(game.activeMode.value, GameMode.sprint);

    game.startRun();

    expect(game.activeMode.value, GameMode.classic);
  });

  testWidgets('revive banks only new progress and completes one run', (
    tester,
  ) async {
    final (game, progress) = await boot(tester);
    game.startRun();
    game.handleTap();
    game.addScore();
    game.addStar();
    game.reportDeath();
    await tester.pump();
    await tester.pump();

    expect(await game.revive(), isTrue);
    game.addScore();
    game.addStar();
    game.reportDeath();
    await tester.pump();
    await tester.pump();

    final snapshot = progress.progressSnapshot;
    expect(snapshot.completedRuns, 1);
    expect(snapshot.totalObstacles, 2);
    expect(snapshot.totalCollectibles, 2);
    expect(progress.stars, 2);
    expect(snapshot.xp, 30);
  });

  testWidgets('retry cannot replace an immutable pending run snapshot', (
    tester,
  ) async {
    final progress = _DelayedProgressRepository();
    final (game, _) = await boot(tester, repository: progress);
    game.startRun();
    game.handleTap();
    game.addScore();
    game.addStar();
    game.reportDeath();
    game.retry();

    await tester.pump();
    progress.release();
    await tester.pump();
    await tester.pump();

    expect(progress.progressSnapshot.completedRuns, 1);
    expect(progress.progressSnapshot.totalObstacles, 1);
    expect(progress.progressSnapshot.totalCollectibles, 1);
    expect(progress.stars, 1);
    expect(game.lastRunProgress.value, isNull);
    expect(game.score.value, 0);
  });
}

class _DelayedProgressRepository extends InMemoryProgressRepository {
  final Completer<void> _submitGate = Completer<void>();

  void release() => _submitGate.complete();

  @override
  Future<bool> submitScore(int score) async {
    await _submitGate.future;
    return super.submitScore(score);
  }
}

class _FarAwayDirector implements DifficultyDirector {
  const _FarAwayDirector();
  @override
  SpawnConfig next(int score, Random rng) => const SpawnConfig(
    kind: ObstacleKind.circleRing,
    gapAbovePrevious: 100000,
    rotationSpeed: baseRotationSpeed,
    segments: baseSegmentCount,
    radius: baseObstacleRadius,
  );
}
