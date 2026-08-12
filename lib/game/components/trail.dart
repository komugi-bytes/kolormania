import 'dart:ui';

import 'package:flame/components.dart';

import '../../app/game_variant.dart';

/// Fading breadcrumb trail behind the ball.
///
/// Lives in **world space** rather than as a child of the player: a child would
/// be dragged along by the parent transform every frame, which is the one thing
/// a trail must not do.
///
/// Points are recycled through a fixed-length ring buffer so a long run never
/// grows the heap — the juice wave can make this prettier, but it must stay
/// allocation-free per frame.
class Trail extends Component {
  Trail({
    this.variant = GameVariant.colorFun,
    this.lifetime = 0.4,
    this.emitInterval = 0.016,
    this.capacity = 40,
  }) : assert(capacity > 0, 'capacity must be positive');

  /// Seconds a point takes to fade out completely.
  final double lifetime;
  final GameVariant variant;

  /// Minimum seconds between two emitted points, so the trail looks the same
  /// at 60fps and at 120fps.
  final double emitInterval;

  final int capacity;

  final List<_TrailPoint> _points = [];
  int _head = 0;
  double _sinceEmit = 0;

  final Paint _paint = Paint();

  /// Records the ball's current world position. Called by the player rather
  /// than pulled from it, so a skin that has no trail costs nothing.
  void emit(Vector2 position, Color color, double radius) {
    if (_sinceEmit < emitInterval) {
      return;
    }
    _sinceEmit = 0;
    if (_points.length < capacity) {
      _points.add(_TrailPoint(position.x, position.y, color, radius));
      return;
    }
    _points[_head]
      ..x = position.x
      ..y = position.y
      ..color = color
      ..radius = radius
      ..age = 0;
    _head = (_head + 1) % capacity;
  }

  /// Drops every live point, so a retry does not smear the previous run across
  /// the new board.
  void clear() {
    _points.clear();
    _head = 0;
  }

  @override
  void update(double dt) {
    _sinceEmit += dt;
    for (final point in _points) {
      point.age += dt;
    }
  }

  @override
  void render(Canvas canvas) {
    for (final point in _points) {
      final life = 1 - point.age / lifetime;
      if (life <= 0) {
        continue;
      }
      _paint.color = point.color.withValues(alpha: life * 0.55);
      final center = Offset(point.x, point.y);
      final radius = point.radius * life;
      switch (variant.config.particleStyle) {
        case ParticleStyle.sparks:
        case ParticleStyle.droplets:
          canvas.drawCircle(center, radius, _paint);
        case ParticleStyle.polygons:
        case ParticleStyle.shards:
          canvas.drawPath(
            Path()
              ..moveTo(center.dx, center.dy - radius)
              ..lineTo(center.dx + radius, center.dy)
              ..lineTo(center.dx, center.dy + radius)
              ..lineTo(center.dx - radius, center.dy)
              ..close(),
            _paint,
          );
        case ParticleStyle.sugar:
          canvas.drawRect(
            Rect.fromCenter(
              center: center,
              width: radius * 1.4,
              height: radius * 1.4,
            ),
            _paint,
          );
        case ParticleStyle.paws:
          canvas.drawCircle(center, radius * .72, _paint);
          canvas.drawCircle(
            center + Offset(-radius * .65, -radius * .65),
            radius * .3,
            _paint,
          );
          canvas.drawCircle(
            center + Offset(radius * .65, -radius * .65),
            radius * .3,
            _paint,
          );
        case ParticleStyle.comets:
          canvas.drawLine(
            center,
            center + Offset(0, radius * 2.2),
            _paint..strokeWidth = radius * .55,
          );
          canvas.drawCircle(center, radius * .7, _paint);
      }
    }
  }
}

class _TrailPoint {
  _TrailPoint(this.x, this.y, this.color, this.radius);

  double x;
  double y;
  Color color;
  double radius;
  double age = 0;
}
