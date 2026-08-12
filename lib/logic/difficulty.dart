import 'dart:math';

/// The obstacle families the spawner can produce. Unlock thresholds live in the
/// difficulty director, not here. See docs/GAME_DESIGN.md §6.
enum ObstacleKind {
  circleRing,
  crossBar,
  doubleRing,
  squareRing,
  pendulum,
  oscillator,
}

/// A fully-resolved instruction for spawning one obstacle. The world component
/// translates this into a concrete [ObstacleComponent]; it makes no balance
/// decisions of its own.
class SpawnConfig {
  const SpawnConfig({
    required this.kind,
    required this.gapAbovePrevious,
    required this.rotationSpeed,
    required this.segments,
    required this.radius,
    this.secondaryRotationSpeed,
    this.amplitude,
  });

  final ObstacleKind kind;

  /// Vertical distance above the previous obstacle, in play-space units.
  final double gapAbovePrevious;

  /// Radians per second. Sign selects direction.
  final double rotationSpeed;

  final int segments;
  final double radius;

  /// Inner ring speed for [ObstacleKind.doubleRing]; null otherwise.
  final double? secondaryRotationSpeed;

  /// Swing or travel amplitude for [ObstacleKind.pendulum] and
  /// [ObstacleKind.oscillator]; null otherwise.
  final double? amplitude;

  SpawnConfig copyWith({
    ObstacleKind? kind,
    double? gapAbovePrevious,
    double? rotationSpeed,
    int? segments,
    double? radius,
    double? secondaryRotationSpeed,
    double? amplitude,
    bool clearSecondaryRotationSpeed = false,
    bool clearAmplitude = false,
  }) => SpawnConfig(
    kind: kind ?? this.kind,
    gapAbovePrevious: gapAbovePrevious ?? this.gapAbovePrevious,
    rotationSpeed: rotationSpeed ?? this.rotationSpeed,
    segments: segments ?? this.segments,
    radius: radius ?? this.radius,
    secondaryRotationSpeed:
        clearSecondaryRotationSpeed
            ? null
            : secondaryRotationSpeed ?? this.secondaryRotationSpeed,
    amplitude: clearAmplitude ? null : amplitude ?? this.amplitude,
  );

  @override
  String toString() =>
      'SpawnConfig($kind, gap: $gapAbovePrevious, '
      'speed: $rotationSpeed, segments: $segments, r: $radius)';
}

/// Maps progress to spawn difficulty.
///
/// Implementations must be a **pure function of `(score, rng)`** so a run is
/// reproducible from a seed and the whole curve is unit testable. No reading of
/// wall-clock time, no hidden mutable state beyond the passed [Random].
///
/// Ramp in plateaus, never linearly, and never step two levers on the same
/// spawn — see docs/GAME_DESIGN.md §7.
abstract class DifficultyDirector {
  SpawnConfig next(int score, Random rng);
}

/// Score at which each kind is first allowed to spawn. See design §6.
const Map<ObstacleKind, int> obstacleUnlockScore = {
  ObstacleKind.circleRing: 0,
  ObstacleKind.crossBar: 6,
  ObstacleKind.doubleRing: 12,
  ObstacleKind.squareRing: 20,
  ObstacleKind.pendulum: 30,
  ObstacleKind.oscillator: 40,
};

/// The shipped difficulty curve.
///
/// Every lever is a lookup into a hand-authored plateau table rather than a
/// formula, for two reasons: a table makes "5–8 obstacles stable, then a step"
/// verifiable by reading it, and it lets the step scores be hand-placed so that
/// **no two levers ever step on the same spawn** — the thing players read as
/// the game cheating. The full step schedule is:
///
/// ```
/// kind      6  8 12 14 20 22 30 32 40 42   (unlock, then pool widening)
/// rotation  5 11 17 24 29 35 43 49
/// segments 26 34
/// gap      33 39 46
/// radius   44 51 57
/// ```
///
/// The sets are disjoint, and consecutive steps within a lever are 5–8 spawns
/// apart. Nothing here reads the clock or keeps state, so `next(score, rng)` is
/// reproducible from a seed.
class ScoreDifficultyDirector implements DifficultyDirector {
  const ScoreDifficultyDirector();

  /// Design §7 bounds, published so tests and tuning can assert against them
  /// rather than re-deriving the tables.
  static const double minRotationSpeed = 0.45;
  static const double maxRotationSpeed = 1.10;
  static const double maxGap = 300;
  static const double minGap = 240;
  static const double maxRadius = 70;
  static const double minRadius = 58;
  static const int minSegments = 4;
  static const int maxSegments = 6;

  /// A freshly unlocked kind spawns alone for this many obstacles before it
  /// joins the mixed pool, so the player gets to learn it in isolation (§6).
  static const int soloIntroSpawns = 2;

  /// Rotation magnitude, 0.45 → 1.10 rad/s reached by score 49.
  static const List<(int, double)> _rotationSteps = [
    (0, 0.45),
    (5, 0.53),
    (11, 0.61),
    (17, 0.69),
    (24, 0.77),
    (29, 0.86),
    (35, 0.94),
    (43, 1.02),
    (49, 1.10),
  ];

  /// Segment count on kinds that support more than four sections. First step
  /// lands after score 25 per §7.
  static const List<(int, int)> _segmentSteps = [(0, 4), (26, 5), (34, 6)];

  /// Vertical spacing, tightening after score 30.
  static const List<(int, double)> _gapSteps = [
    (0, 300),
    (33, 280),
    (39, 260),
    (46, 240),
  ];

  /// Obstacle radius, shrinking after score 40 with a hard floor at 58.
  static const List<(int, double)> _radiusSteps = [
    (0, 70),
    (44, 66),
    (51, 62),
    (57, 58),
  ];

  /// A square frame has exactly four edges; every other family is a ring or a
  /// hub and takes the scheduled segment count.
  static const Set<ObstacleKind> _fixedFourSegmentKinds = {
    ObstacleKind.squareRing,
  };

  @override
  SpawnConfig next(int score, Random rng) {
    // Drawn unconditionally and in a fixed order so the number of rng calls per
    // spawn never depends on the branch taken — that is what makes a replay
    // from a seed bit-identical.
    final clockwise = rng.nextBool();
    final kindRoll = rng.nextDouble();
    final motionRoll = rng.nextDouble();

    final kind = _kindFor(score, kindRoll);
    final speed = _plateau(_rotationSteps, score) * (clockwise ? 1 : -1);
    final segments =
        _fixedFourSegmentKinds.contains(kind)
            ? 4
            : _plateau(_segmentSteps, score);

    return SpawnConfig(
      kind: kind,
      gapAbovePrevious: _plateau(_gapSteps, score),
      rotationSpeed: speed,
      segments: segments,
      radius: max(minRadius, _plateau(_radiusSteps, score)),
      // Counter-rotation is what makes a double ring read as two shapes; the
      // slower inner ring keeps the combined pattern legible.
      secondaryRotationSpeed:
          kind == ObstacleKind.doubleRing ? -speed * 0.75 : null,
      amplitude: switch (kind) {
        // Radians of swing to either side of vertical.
        ObstacleKind.pendulum => 0.5 + motionRoll * 0.5,
        // Peak vertical travel from the spawn position, in play-space units.
        // Capped low: two adjacent oscillators at the 240px gap must still
        // leave the player room to pass between them.
        ObstacleKind.oscillator => 18 + motionRoll * 12,
        _ => null,
      },
    );
  }

  /// Kinds legal at [score], with a freshly unlocked one crowding out the rest
  /// for its first [soloIntroSpawns] spawns.
  ObstacleKind _kindFor(int score, double roll) {
    final pool = <ObstacleKind>[];
    for (final entry in obstacleUnlockScore.entries) {
      final unlocked = entry.value;
      if (score < unlocked) continue;
      if (unlocked > 0 && score - unlocked < soloIntroSpawns) return entry.key;
      pool.add(entry.key);
    }
    return pool[(roll * pool.length).floor().clamp(0, pool.length - 1)];
  }

  /// Value of a plateaued lever at [score]: the last step whose threshold has
  /// been passed. [steps] must be sorted ascending and start at score 0.
  static T _plateau<T>(List<(int, T)> steps, int score) {
    var value = steps.first.$2;
    for (final (from, next) in steps) {
      if (score < from) break;
      value = next;
    }
    return value;
  }
}

/// Color Fun's authored rhythm sequences layered over the standard curve.
///
/// These short, predictable waves teach the player to read consecutive shapes
/// instead of presenting every obstacle as an unrelated random event. The base
/// director is still called first, preserving deterministic RNG consumption.
class ColorFunDifficultyDirector implements DifficultyDirector {
  const ColorFunDifficultyDirector({
    this.base = const ScoreDifficultyDirector(),
  });

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // Alternating ring/cross/ring waves begin once both families are familiar.
    final ringWaveStep = (score - 10) % 12;
    if (score >= 10 && ringWaveStep < 3) {
      final step = ringWaveStep;
      final kind = step == 1 ? ObstacleKind.crossBar : ObstacleKind.circleRing;
      final direction = step.isEven ? 1.0 : -1.0;
      return config.copyWith(
        kind: kind,
        rotationSpeed: config.rotationSpeed.abs() * direction,
        segments: 4,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: true,
      );
    }

    // A mirrored frame corridor gives advanced runs a recognisable landmark.
    final frameWaveStep = (score - 28) % 16;
    if (score >= 28 && frameWaveStep < 3) {
      final step = frameWaveStep;
      return config.copyWith(
        kind: step == 1 ? ObstacleKind.crossBar : ObstacleKind.squareRing,
        rotationSpeed: config.rotationSpeed.abs() * (step.isEven ? 1.0 : -1.0),
        segments: 4,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: true,
      );
    }

    return config;
  }
}

/// Fruit Fun's authored orchard rhythms layered over the shared curve.
class FruitFunDifficultyDirector implements DifficultyDirector {
  const FruitFunDifficultyDirector({
    this.base = const ScoreDifficultyDirector(),
  });

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // A counter-rotating fruit-wheel sequence after double rings are learned.
    final wheelStep = (score - 16) % 14;
    if (score >= 16 && wheelStep < 3) {
      final step = wheelStep;
      final speed = config.rotationSpeed.abs() * (step.isEven ? 1.0 : -1.0);
      final kind =
          step == 1 ? ObstacleKind.circleRing : ObstacleKind.doubleRing;
      return config.copyWith(
        kind: kind,
        rotationSpeed: speed,
        segments: 4,
        secondaryRotationSpeed:
            kind == ObstacleKind.doubleRing ? -speed * 0.75 : null,
        clearSecondaryRotationSpeed: kind != ObstacleKind.doubleRing,
        clearAmplitude: true,
      );
    }

    // Two swinging branches around a steady ring in advanced runs.
    final branchStep = (score - 34) % 18;
    if (score >= 34 && branchStep < 3) {
      final step = branchStep;
      final kind = step == 1 ? ObstacleKind.circleRing : ObstacleKind.pendulum;
      return config.copyWith(
        kind: kind,
        rotationSpeed: config.rotationSpeed.abs() * (step.isEven ? 1.0 : -1.0),
        segments: 4,
        amplitude: kind == ObstacleKind.pendulum ? 0.72 : null,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: kind != ObstacleKind.pendulum,
      );
    }

    return config;
  }
}

/// Shape Fun's authored blueprint sequences layered over the shared curve.
class ShapeFunDifficultyDirector implements DifficultyDirector {
  const ShapeFunDifficultyDirector({
    this.base = const ScoreDifficultyDirector(),
  });

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // A readable circle/square/cross geometry lesson.
    final studyStep = (score - 24) % 15;
    if (score >= 24 && studyStep < 3) {
      final kinds = [
        ObstacleKind.circleRing,
        ObstacleKind.squareRing,
        ObstacleKind.crossBar,
      ];
      return config.copyWith(
        kind: kinds[studyStep],
        rotationSpeed:
            config.rotationSpeed.abs() * (studyStep.isEven ? 1.0 : -1.0),
        segments: 4,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: true,
      );
    }

    // Moving/static/moving symmetry for advanced blueprint timing.
    final motionStep = (score - 44) % 18;
    if (score >= 44 && motionStep < 3) {
      final moving = motionStep != 1;
      final speed =
          config.rotationSpeed.abs() * (motionStep.isEven ? 1.0 : -1.0);
      return config.copyWith(
        kind: moving ? ObstacleKind.oscillator : ObstacleKind.doubleRing,
        rotationSpeed: speed,
        segments: config.segments,
        secondaryRotationSpeed: moving ? null : -speed * 0.75,
        amplitude: moving ? 22 : null,
        clearSecondaryRotationSpeed: moving,
        clearAmplitude: !moving,
      );
    }

    return config;
  }
}

/// Candy Fun's authored confectionery rhythms layered over the shared curve.
class CandyFunDifficultyDirector implements DifficultyDirector {
  const CandyFunDifficultyDirector({
    this.base = const ScoreDifficultyDirector(),
  });

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // A circle/double/circle swirl after double rings are introduced.
    final swirlStep = (score - 16) % 13;
    if (score >= 16 && swirlStep < 3) {
      final doubled = swirlStep == 1;
      final speed =
          config.rotationSpeed.abs() * (swirlStep.isEven ? 1.0 : -1.0);
      return config.copyWith(
        kind: doubled ? ObstacleKind.doubleRing : ObstacleKind.circleRing,
        rotationSpeed: speed,
        segments: 4,
        secondaryRotationSpeed: doubled ? -speed * .75 : null,
        clearSecondaryRotationSpeed: !doubled,
        clearAmplitude: true,
      );
    }

    // A wrapped square corridor around a moving center at higher scores.
    final wrapperStep = (score - 45) % 17;
    if (score >= 45 && wrapperStep < 3) {
      final moving = wrapperStep == 1;
      return config.copyWith(
        kind: moving ? ObstacleKind.oscillator : ObstacleKind.squareRing,
        rotationSpeed:
            config.rotationSpeed.abs() * (wrapperStep.isEven ? 1.0 : -1.0),
        segments: 4,
        amplitude: moving ? 20 : null,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: !moving,
      );
    }

    return config;
  }
}

/// Animal Fun's authored pack formations layered over the shared curve.
class AnimalFunDifficultyDirector implements DifficultyDirector {
  const AnimalFunDifficultyDirector({
    this.base = const ScoreDifficultyDirector(),
  });

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // Two guarding cross bars around a steady ring.
    final guardStep = (score - 10) % 14;
    if (score >= 10 && guardStep < 3) {
      final guarding = guardStep != 1;
      return config.copyWith(
        kind: guarding ? ObstacleKind.crossBar : ObstacleKind.circleRing,
        rotationSpeed:
            config.rotationSpeed.abs() * (guardStep.isEven ? 1.0 : -1.0),
        segments: 4,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: true,
      );
    }

    // A pouncing moving formation after every motion family is known.
    final pounceStep = (score - 44) % 19;
    if (score >= 44 && pounceStep < 3) {
      final swinging = pounceStep != 1;
      return config.copyWith(
        kind: swinging ? ObstacleKind.pendulum : ObstacleKind.oscillator,
        rotationSpeed:
            config.rotationSpeed.abs() * (pounceStep.isEven ? 1.0 : -1.0),
        segments: 4,
        amplitude: swinging ? .68 : 20,
        clearSecondaryRotationSpeed: true,
      );
    }

    return config;
  }
}

/// Gem Fun's authored faceted formations layered over the shared curve.
class GemFunDifficultyDirector implements DifficultyDirector {
  const GemFunDifficultyDirector({this.base = const ScoreDifficultyDirector()});

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // A round/square/round cut sequence once frames have been introduced.
    final facetStep = (score - 22) % 15;
    if (score >= 22 && facetStep < 3) {
      final framed = facetStep == 1;
      return config.copyWith(
        kind: framed ? ObstacleKind.squareRing : ObstacleKind.circleRing,
        rotationSpeed:
            config.rotationSpeed.abs() * (facetStep.isEven ? 1.0 : -1.0),
        segments: 4,
        clearSecondaryRotationSpeed: true,
        clearAmplitude: true,
      );
    }

    // Double rings refract around a moving centre in advanced runs.
    final refractionStep = (score - 42) % 19;
    if (score >= 42 && refractionStep < 3) {
      final moving = refractionStep == 1;
      final speed =
          config.rotationSpeed.abs() * (refractionStep.isEven ? 1.0 : -1.0);
      return config.copyWith(
        kind: moving ? ObstacleKind.oscillator : ObstacleKind.doubleRing,
        rotationSpeed: speed,
        segments: config.segments,
        secondaryRotationSpeed: moving ? null : -speed * .75,
        amplitude: moving ? 24 : null,
        clearSecondaryRotationSpeed: moving,
        clearAmplitude: !moving,
      );
    }

    return config;
  }
}

/// Space Fun's authored orbital formations layered over the shared curve.
class SpaceFunDifficultyDirector implements DifficultyDirector {
  const SpaceFunDifficultyDirector({
    this.base = const ScoreDifficultyDirector(),
  });

  final DifficultyDirector base;

  @override
  SpawnConfig next(int score, Random rng) {
    final config = base.next(score, rng);

    // Counter-rotating rings create a recognisable launch window.
    final launchStep = (score - 14) % 14;
    if (score >= 14 && launchStep < 3) {
      final doubled = launchStep == 1;
      final speed =
          config.rotationSpeed.abs() * (launchStep.isEven ? 1.0 : -1.0);
      return config.copyWith(
        kind: doubled ? ObstacleKind.doubleRing : ObstacleKind.circleRing,
        rotationSpeed: speed,
        segments: 4,
        secondaryRotationSpeed: doubled ? -speed * .75 : null,
        clearSecondaryRotationSpeed: !doubled,
        clearAmplitude: true,
      );
    }

    // A pendulum slingshot around an oscillating satellite in advanced runs.
    final slingshotStep = (score - 45) % 20;
    if (score >= 45 && slingshotStep < 3) {
      final satellite = slingshotStep == 1;
      return config.copyWith(
        kind: satellite ? ObstacleKind.oscillator : ObstacleKind.pendulum,
        rotationSpeed:
            config.rotationSpeed.abs() * (slingshotStep.isEven ? 1.0 : -1.0),
        segments: 4,
        amplitude: satellite ? 26 : .78,
        clearSecondaryRotationSpeed: true,
      );
    }

    return config;
  }
}
