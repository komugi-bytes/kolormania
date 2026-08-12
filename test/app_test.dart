import 'package:colorfun/app/haptics.dart';
import 'package:colorfun/audio/audio_controller.dart';
import 'package:colorfun/data/in_memory_repositories.dart';
import 'package:colorfun/game/color_switch_game.dart';
import 'package:colorfun/game/game_phase.dart';
import 'package:colorfun/main.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The composition root, assembled exactly as `main()` assembles it but with
/// fakes in place of the plugin-backed collaborators.
///
/// This is the test that would have caught the app shipping with a working game
/// nobody could reach: everything below was already unit tested in isolation
/// before any of it was wired to `runApp`.
void main() {
  testWidgets('boots into a playable game with no routes', (tester) async {
    await tester.pumpWidget(
      ColorfunApp(
        settings: InMemorySettingsRepository(hasSeenTutorial: true),
        progress: InMemoryProgressRepository(),
        audio: const NullAudioController(),
        haptics: const NullHaptics(),
      ),
    );
    await tester.pump();
    await tester.pump();

    final game =
        tester
            .widget<GameWidget<ColorSwitchGame>>(
              find.byType(GameWidget<ColorSwitchGame>),
            )
            .game!;
    expect(game, isNotNull);

    // Screens are overlays, never routes: a Navigator push would tear the world
    // down and restart the music (§5).
    expect(find.byType(MaterialApp), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('PLAY'), findsOneWidget);

    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump();
    expect(find.text('TAP TO START'), findsOneWidget);
  });

  testWidgets('a first launch opens the tutorial', (tester) async {
    await tester.pumpWidget(
      ColorfunApp(
        settings: InMemorySettingsRepository(hasSeenTutorial: false),
        progress: InMemoryProgressRepository(),
        audio: const NullAudioController(),
        haptics: const NullHaptics(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(find.text('TAP TO JUMP'), findsOneWidget);
  });

  testWidgets('the game instance survives a rebuild of the app', (
    tester,
  ) async {
    final settings = InMemorySettingsRepository(hasSeenTutorial: true);
    final progress = InMemoryProgressRepository();

    Widget app(String title) => ColorfunApp(
      key: const ValueKey('app'),
      settings: settings,
      progress: progress,
      audio: const NullAudioController(),
      haptics: const NullHaptics(),
    );

    await tester.pumpWidget(app('a'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    final before =
        tester
            .widget<GameWidget<ColorSwitchGame>>(
              find.byType(GameWidget<ColorSwitchGame>),
            )
            .game;

    await tester.pumpWidget(app('b'));
    await tester.pump();

    final after =
        tester
            .widget<GameWidget<ColorSwitchGame>>(
              find.byType(GameWidget<ColorSwitchGame>),
            )
            .game;

    // Rebuilding must not construct a second game: that would restart the BGM
    // and drop the run in progress.
    expect(identical(before, after), isTrue);
  });

  testWidgets('phase drives which screen is on top', (tester) async {
    await tester.pumpWidget(
      ColorfunApp(
        settings: InMemorySettingsRepository(hasSeenTutorial: true),
        progress: InMemoryProgressRepository(),
        audio: const NullAudioController(),
        haptics: const NullHaptics(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('SETTINGS'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pump();

    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('PLAY'), findsNothing);
    expect(GamePhase.settings.simulates, isFalse);
  });
}
