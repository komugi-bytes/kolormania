/// The single state variable driving which overlays are mounted and whether the
/// simulation steps. See docs/GAME_DESIGN.md §5.
enum GamePhase {
  loading,
  menu,
  howTo,

  /// Board is built and visible, waiting for the first tap. No gravity yet.
  ready,

  playing,
  paused,

  /// Frozen on the death frame, game over overlay showing.
  dead,

  shop,
  settings,
  progression,
  modeSelect,
}

extension GamePhaseX on GamePhase {
  /// Whether the simulation advances in this phase.
  bool get simulates => this == GamePhase.playing;

  /// Whether gameplay is on screen behind the overlay.
  bool get showsBoard =>
      this == GamePhase.ready ||
      this == GamePhase.playing ||
      this == GamePhase.paused ||
      this == GamePhase.dead;
}

/// Overlay identifiers registered on the single `GameWidget`. One per screen.
abstract final class Overlays {
  static const loading = 'loading';
  static const menu = 'menu';
  static const howTo = 'howTo';
  static const hud = 'hud';
  static const pause = 'pause';
  static const gameOver = 'gameOver';
  static const shop = 'shop';
  static const settings = 'settings';
  static const progression = 'progression';
  static const modeSelect = 'modeSelect';
}
