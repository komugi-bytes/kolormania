import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Tap feedback for every button in the kit: shrink under the finger, spring
/// back with a little overshoot on release.
///
/// The release uses a real spring rather than a curve so that a fast double tap
/// picks up the current scale and its velocity instead of snapping — the thing
/// that makes a RETRY button feel cheap.
class PressScale extends StatefulWidget {
  const PressScale({
    required this.child,
    this.onPressed,
    this.pressedScale = 0.94,
    this.overshoot = true,
    super.key,
  });

  final Widget child;

  /// A null callback disables the widget: no gestures, no animation.
  final VoidCallback? onPressed;

  /// Scale held while the finger is down.
  final double pressedScale;

  /// Whether the spring is allowed to pass 1.0 on the way back.
  final bool overshoot;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale>
    with SingleTickerProviderStateMixin {
  /// 0 = at rest, 1 = fully pressed. Allowed to go negative so the spring can
  /// overshoot past the resting scale.
  late final AnimationController _press = AnimationController.unbounded(
    vsync: this,
  );

  static const SpringDescription _spring = SpringDescription(
    mass: 1,
    stiffness: 520,
    damping: 20,
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    _press.animateTo(
      1,
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
    );
  }

  void _release() {
    _press.animateWith(
      SpringSimulation(_spring, _press.value, 0, _press.velocity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? _down : null,
      onTapUp: enabled ? (_) => _release() : null,
      onTapCancel: enabled ? _release : null,
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _press,
        builder: (context, child) {
          var t = _press.value;
          if (!widget.overshoot && t < 0) t = 0;
          return Transform.scale(
            scale: 1 - (1 - widget.pressedScale) * t,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
