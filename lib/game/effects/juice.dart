import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../app/game_variant.dart';

/// Camera shake, as trauma that decays rather than a scripted animation.
///
/// Callers [add] trauma; the controller squares it before turning it into an
/// offset, which is what makes a small bump feel small and a big one feel
/// violent from a single knob. Trauma is capped at 1 so two events in the same
/// frame cannot stack into a seizure.
///
/// It is a plain object, not a component: the world already writes the camera
/// position every frame in `_applyCamera`, and a component fighting it for the
/// same value would be a race with no winner.
class ShakeController {
  ShakeController({this.decayPerSecond = 2.4, int seed = 8675309})
    : _rng = Random(seed);

  /// Trauma bled off per second. At 2.4 a full-strength shake is gone in about
  /// 0.4s — long enough to feel, short enough not to blur the next obstacle.
  final double decayPerSecond;

  final Random _rng;

  double _trauma = 0;
  double _x = 0;
  double _y = 0;

  double get trauma => _trauma;

  /// Current horizontal shake offset in play-space units.
  double get offsetX => _x;

  /// Current vertical shake offset in play-space units.
  double get offsetY => _y;

  bool get isShaking => _trauma > 0;

  void add(double amount) {
    _trauma = min(1, _trauma + amount);
  }

  /// Drops all shake, e.g. when a new run rebuilds the board.
  void reset() {
    _trauma = 0;
    _x = 0;
    _y = 0;
  }

  /// Advances the decay and picks the frame's offset.
  ///
  /// [magnitude] is the peak displacement at full trauma.
  void update(double dt, {double magnitude = 14}) {
    if (_trauma <= 0) {
      _x = 0;
      _y = 0;
      return;
    }
    _trauma = max(0, _trauma - decayPerSecond * dt);
    final shake = _trauma * _trauma * magnitude;
    _x = (_rng.nextDouble() * 2 - 1) * shake;
    _y = (_rng.nextDouble() * 2 - 1) * shake;
  }
}

/// A one-shot ring of particles, used for star pickups and colour switches.
///
/// Self-removing, allocation-bounded, and deliberately short: it exists to
/// confirm a pickup landed, not to be looked at. It only ever plays during
/// [GamePhase.playing] — the game stops stepping the tree outside that, so
/// nothing here is written to survive a pause.
class Burst extends Component {
  Burst({
    required this.position,
    required this.color,
    this.count = 10,
    this.speed = 120,
    this.lifetime = 0.42,
    this.particleRadius = 3,
    this.style = ParticleStyle.sparks,
    int seed = 20240719,
  }) : _rng = Random(seed);

  final Vector2 position;
  final Color color;
  final int count;

  /// Play-space units per second at emission. Particles ease out from there.
  final double speed;

  final double lifetime;
  final double particleRadius;
  final ParticleStyle style;

  final Random _rng;
  final List<double> _angles = [];
  final List<double> _speeds = [];

  double _age = 0;

  final Paint _paint = Paint()..isAntiAlias = true;

  @override
  Future<void> onLoad() async {
    // Jittered around an even ring rather than fully random, so a ten-particle
    // burst never happens to fire all of them the same way.
    final step = 2 * pi / count;
    for (var i = 0; i < count; i++) {
      _angles.add(i * step + (_rng.nextDouble() - 0.5) * step * 0.7);
      _speeds.add(speed * (0.55 + _rng.nextDouble() * 0.45));
    }
  }

  @override
  void update(double dt) {
    _age += dt;
    if (_age >= lifetime) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_age / lifetime).clamp(0.0, 1.0);
    if (t >= 1) return;
    // Ease-out travel with a linear fade: the particles slow as they thin, which
    // is what stops the burst from reading as a hard pop.
    final travel = 1 - (1 - t) * (1 - t);
    final fade = 1 - t;
    _paint.color = color.withValues(alpha: fade);

    for (var i = 0; i < _angles.length; i++) {
      final distance = _speeds[i] * lifetime * travel;
      final center = Offset(
        position.x + cos(_angles[i]) * distance,
        position.y + sin(_angles[i]) * distance,
      );
      final radius = particleRadius * fade;
      switch (style) {
        case ParticleStyle.sparks:
        case ParticleStyle.droplets:
          canvas.drawCircle(center, radius, _paint);
        case ParticleStyle.polygons:
        case ParticleStyle.shards:
          canvas.drawPath(
            Path()
              ..moveTo(center.dx, center.dy - radius)
              ..lineTo(center.dx + radius, center.dy + radius)
              ..lineTo(center.dx - radius, center.dy + radius)
              ..close(),
            _paint,
          );
        case ParticleStyle.sugar:
          canvas.drawRect(
            Rect.fromCenter(
              center: center,
              width: radius * 1.5,
              height: radius * 1.5,
            ),
            _paint,
          );
        case ParticleStyle.paws:
          canvas.drawCircle(center, radius * .72, _paint);
          canvas.drawCircle(
            center + Offset(-radius * .7, -radius * .65),
            radius * .3,
            _paint,
          );
          canvas.drawCircle(
            center + Offset(radius * .7, -radius * .65),
            radius * .3,
            _paint,
          );
        case ParticleStyle.comets:
          canvas.drawLine(
            center,
            center - Offset.fromDirection(_angles[i], radius * 2.5),
            _paint..strokeWidth = radius * .55,
          );
          canvas.drawCircle(center, radius * .7, _paint);
      }
    }
  }
}
