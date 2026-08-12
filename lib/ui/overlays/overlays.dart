import 'package:flutter/widgets.dart';

import '../../game/color_switch_game.dart';
import '../../game/game_phase.dart';
import 'game_over_overlay.dart';
import 'how_to_overlay.dart';
import 'hud_overlay.dart';
import 'loading_overlay.dart';
import 'menu_overlay.dart';
import 'mode_select_overlay.dart';
import 'pause_overlay.dart';
import 'settings_overlay.dart';
import 'progression_overlay.dart';
import 'shop_overlay.dart';

export 'game_over_overlay.dart';
export 'how_to_overlay.dart';
export 'hud_overlay.dart';
export 'loading_overlay.dart';
export 'menu_overlay.dart';
export 'mode_select_overlay.dart';
export 'pause_overlay.dart';
export 'settings_overlay.dart';
export 'progression_overlay.dart';
export 'shop_overlay.dart';

/// The `overlayBuilderMap` for the app's single `GameWidget`.
///
/// **Every key in [Overlays] must appear here.** `ColorSwitchGame._syncOverlays`
/// guards against unregistered keys rather than asserting, so a missing entry
/// does not crash — the screen simply never appears, and the game sits in a
/// phase with nothing on it. `overlayCoverage` in the widget tests exists to
/// catch exactly that, since the compiler cannot.
///
/// [warmup] is handed to the loading screen: work the composition root started
/// but did not await, which the loading screen is willing to wait a little for.
Map<String, Widget Function(BuildContext, ColorSwitchGame)> buildOverlayMap({
  Future<void>? warmup,
}) {
  return {
    Overlays.loading:
        (context, game) => LoadingOverlay(game: game, warmup: warmup),
    Overlays.menu: (context, game) => MenuOverlay(game: game),
    Overlays.howTo: (context, game) => HowToOverlay(game: game),
    Overlays.hud: (context, game) => HudOverlay(game: game),
    Overlays.pause: (context, game) => PauseOverlay(game: game),
    Overlays.gameOver: (context, game) => GameOverOverlay(game: game),
    Overlays.shop: (context, game) => ShopOverlay(game: game),
    Overlays.settings: (context, game) => SettingsOverlay(game: game),
    Overlays.progression: (context, game) => ProgressionOverlay(game: game),
    Overlays.modeSelect: (context, game) => ModeSelectOverlay(game: game),
  };
}

/// Every overlay key the game can ask for. Kept next to the builder map so the
/// two are read together.
const List<String> allOverlayKeys = [
  Overlays.loading,
  Overlays.menu,
  Overlays.howTo,
  Overlays.hud,
  Overlays.pause,
  Overlays.gameOver,
  Overlays.shop,
  Overlays.settings,
  Overlays.progression,
  Overlays.modeSelect,
];
