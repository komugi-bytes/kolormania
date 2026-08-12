import 'package:colorfun/app/haptics.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/game_phase.dart';
import 'package:colorfun/main.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<ColorSwitchGame> boot(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ColorfunApp(
        settings: InMemorySettingsRepository(hasSeenTutorial: true),
        progress: InMemoryProgressRepository(bestScore: 12),
        audio: const NullAudioController(),
        haptics: const NullHaptics(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    return tester
        .widget<GameWidget<ColorSwitchGame>>(
          find.byType(GameWidget<ColorSwitchGame>),
        )
        .game!;
  }

  test('orientation policy locks phones but frees tablets and desktop', () {
    expect(preferredOrientationsFor(const Size(430, 932)), [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    expect(
      preferredOrientationsFor(const Size(800, 1280)),
      DeviceOrientation.values,
    );
    expect(
      preferredOrientationsFor(const Size(1366, 768)),
      DeviceOrientation.values,
    );
  });

  testWidgets('tablet keeps a centered capped portrait play arena', (
    tester,
  ) async {
    final game = await boot(tester, const Size(800, 1280));
    game.startRun();
    await tester.pump();

    expect(game.camera.viewport.size.x, closeTo(480, .01));
    expect(game.camera.viewport.size.y, closeTo(960, .01));
    expect(game.camera.viewport.position.x, closeTo(160, .01));
    expect(game.camera.viewport.position.y, closeTo(160, .01));

    final hud = tester.getRect(
      find.byKey(const ValueKey('gameplay-hud-arena')),
    );
    expect(hud.size, const Size(480, 960));
    expect(hud.center, const Offset(400, 640));
    expect(
      find.byKey(const ValueKey('gameplay-desktop-context')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact phone still fills the original play arena', (
    tester,
  ) async {
    final game = await boot(tester, const Size(400, 800));
    game.startRun();
    await tester.pump();

    expect(game.camera.viewport.size.x, closeTo(400, .01));
    expect(game.camera.viewport.size.y, closeTo(800, .01));
    expect(game.camera.viewport.position.x, closeTo(0, .01));
    expect(game.camera.viewport.position.y, closeTo(0, .01));
  });

  testWidgets('desktop surrounds the fair arena with useful context', (
    tester,
  ) async {
    final game = await boot(tester, const Size(1366, 768));
    game.startRun();
    await tester.pump();

    expect(game.camera.viewport.size.x, closeTo(384, .01));
    expect(game.camera.viewport.size.y, closeTo(768, .01));
    expect(
      find.byKey(const ValueKey('gameplay-desktop-context')),
      findsOneWidget,
    );
    expect(find.text('Classic'), findsOneWidget);
    expect(find.text('␣  ·  W  ·  ↑'), findsOneWidget);
    expect(find.text('Esc'), findsOneWidget);
    expect(find.text('↵'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keyboard starts, jumps, pauses, resumes, and retries', (
    tester,
  ) async {
    final game = await boot(tester, const Size(1366, 768));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(game.phase, GamePhase.ready);

    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(game.phase, GamePhase.playing);

    game.world.player.velocityY = 0;
    await tester.sendKeyEvent(LogicalKeyboardKey.keyW);
    expect(game.world.player.velocityY, lessThan(0));

    game.world.player.velocityY = 0;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(game.world.player.velocityY, lessThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(game.phase, GamePhase.paused);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(game.phase, GamePhase.playing);

    game.reportDeath();
    await tester.pump();
    expect(game.phase, GamePhase.dead);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(game.phase, GamePhase.ready);
  });
}
