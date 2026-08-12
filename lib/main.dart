import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/haptics.dart';
import 'app/game_variant.dart';
import 'app/palette.dart';
import 'app/theme.dart';
import 'audio/audio_controller.dart';
import 'data/ad_service.dart';
import 'data/progress_repository.dart';
import 'data/settings_repository.dart';
import 'data/shared_preferences_repositories.dart';
import 'game/color_switch_game.dart';
import 'l10n/l10n.dart';
import 'ui/overlays/overlays.dart';
import 'ui/responsive_layout.dart';

/// The composition root. Every collaborator in the app is constructed here and
/// nowhere else, which is what lets the game, the world and all eight overlays
/// be exercised in tests against in-memory fakes with no plugins.
Future<void> main() => bootstrap(GameVariant.colorFun);

Future<void> bootstrap(GameVariant variant) async {
  WidgetsFlutterBinding.ensureInitialized();

  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final logicalSize = view.physicalSize / view.devicePixelRatio;
  await SystemChrome.setPreferredOrientations(
    preferredOrientationsFor(logicalSize),
  );
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Palette.bgBottom,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final settings = SharedPreferencesSettingsRepository();
  final progress = SharedPreferencesProgressRepository();

  // Awaited, and the only thing that is: every repository getter downstream is
  // synchronous and must never be read before its cache is warm.
  await Future.wait([settings.load(), progress.load()]);

  final audio = FlameAudioController(
    assetDirectory: variant.config.audioDirectory,
  );
  final haptics = PlatformHaptics(enabled: settings.haptics);

  // Deliberately not awaited. The audio cache is the one thing that can be slow
  // or simply absent (§10), so the loading screen waits on it with a timeout
  // instead of the whole app blocking on it.
  final warmup = audio.preload();

  runApp(
    ColorfunApp(
      variant: variant,
      settings: settings,
      progress: progress,
      audio: audio,
      haptics: haptics,
      warmup: warmup,
    ),
  );
}

/// Phones keep the thumb-friendly portrait presentation. Tablets are free to
/// rotate and desktop windows remain resizable; the camera itself preserves a
/// fair portrait play lane in every orientation.
List<DeviceOrientation> preferredOrientationsFor(Size logicalSize) =>
    logicalSize.shortestSide < 600
        ? const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]
        : DeviceOrientation.values;

/// The entire widget tree: one `GameWidget`, eight overlays, no routes.
///
/// There is no `Navigator` anywhere by design (§5). Screens are overlays over a
/// single long-lived game instance, so the BGM never restarts, no route
/// transition can tear the world down, and menu-to-gameplay is a phase change
/// rather than a page build.
class ColorfunApp extends StatefulWidget {
  const ColorfunApp({
    this.variant = GameVariant.colorFun,
    required this.settings,
    required this.progress,
    required this.audio,
    required this.haptics,
    this.ads = const StubAdService(),
    this.warmup,
    super.key,
  });

  final SettingsRepository settings;
  final GameVariant variant;
  final ProgressRepository progress;
  final AudioController audio;
  final Haptics haptics;
  final AdService ads;

  /// Work started by the composition root that the loading screen may wait on.
  final Future<void>? warmup;

  @override
  State<ColorfunApp> createState() => _ColorfunAppState();
}

class _ColorfunAppState extends State<ColorfunApp> {
  /// Built once and held for the life of the app. Rebuilding it would restart
  /// the music and drop the run.
  late final ColorSwitchGame _game = ColorSwitchGame(
    variant: widget.variant,
    audio: widget.audio,
    progress: widget.progress,
    settings: widget.settings,
    ads: widget.ads,
    haptics: widget.haptics,
  );

  late final Map<String, Widget Function(BuildContext, ColorSwitchGame)>
  _overlays = buildOverlayMap(warmup: widget.warmup);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (_) => widget.variant.displayName,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      // Pinned dark: the game is a dark neon canvas and a light chrome would
      // fight the gameplay colours, which are the only saturated things allowed
      // on screen.
      themeMode: ThemeMode.dark,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      home: Scaffold(
        backgroundColor: Palette.bgBottom,
        body: Stack(
          fit: StackFit.expand,
          children: [
            _GameplayWindowBackdrop(variant: widget.variant),
            GameWidget<ColorSwitchGame>(
              game: _game,
              overlayBuilderMap: _overlays,
            ),
          ],
        ),
      ),
    );
  }
}

class _GameplayWindowBackdrop extends StatelessWidget {
  const _GameplayWindowBackdrop({required this.variant});

  final GameVariant variant;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = AppResponsiveLayout.fromConstraints(constraints);
        if (layout.isCompact) {
          return const SizedBox.expand(
            child: ColoredBox(color: Palette.bgBottom),
          );
        }
        final accent = variant.color(variant.config.menu.accentIndex);
        return SizedBox.expand(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.15,
                colors: [
                  accent.withValues(alpha: .12),
                  variant.config.backgroundTop.withValues(alpha: .72),
                  variant.config.backgroundBottom,
                ],
                stops: const [0, .46, 1],
              ),
            ),
          ),
        );
      },
    );
  }
}
