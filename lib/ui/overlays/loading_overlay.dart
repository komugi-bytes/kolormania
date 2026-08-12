import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../game/color_switch_game.dart';

/// Screen 1: a bouncing ball while the app warms up.
///
/// The heavy work — repositories, preferences — is already done by the time this
/// mounts; the composition root awaits it before the game exists at all, which
/// is what lets every repository getter downstream be synchronous. What is left
/// is the audio cache, which is handed over as [warmup] and *not* blocked on
/// past [maxWait]: a slow or missing audio asset must never hold the player at a
/// loading screen, because the controller degrades to silence anyway.
///
/// [minimumDisplay] stops the screen from flashing past in two frames on a warm
/// start. It is short enough to stay inside the 2s cold-start budget (§12).
class LoadingOverlay extends StatefulWidget {
  const LoadingOverlay({
    required this.game,
    this.warmup,
    this.minimumDisplay = const Duration(milliseconds: 550),
    this.maxWait = const Duration(seconds: 3),
    super.key,
  });

  final ColorSwitchGame game;

  /// Work the loading screen is willing to wait for. Null waits for nothing but
  /// [minimumDisplay].
  final Future<void>? warmup;

  final Duration minimumDisplay;
  final Duration maxWait;

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    unawaited(_advance());
  }

  Future<void> _advance() async {
    await Future.wait([
      Future<void>.delayed(widget.minimumDisplay),
      if (widget.warmup != null)
        widget.warmup!.timeout(
          widget.maxWait,
          // A cache that never warmed is not an error worth showing anyone: the
          // audio controller has already muted whatever failed.
          onTimeout: () {},
        ),
    ]);
    if (mounted) {
      widget.game.finishLoading();
    }
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Palette.bgBottom,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 96,
              width: 96,
              child: AnimatedBuilder(
                animation: _bounce,
                builder:
                    (context, _) => CustomPaint(
                      painter: _BouncingBallPainter(_bounce.value),
                    ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              widget.game.variant.wordmark,
              style: AppType.label.copyWith(letterSpacing: 6),
            ),
          ],
        ),
      ),
    );
  }
}

/// The logo: one ball falling and rising through all four gameplay colours, so
/// the loading screen is already teaching the only rule the game has.
class _BouncingBallPainter extends CustomPainter {
  const _BouncingBallPainter(this.t);

  /// 0 at the apex, 1 at the floor.
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = 13.0;
    final floor = size.height - radius;
    // Quadratic in t, so the ball hangs at the top and snaps through the bottom
    // the way the real one does under gravity.
    final y = radius + (floor - radius) * (t * t);

    // Colour steps once per bounce rather than lerping: the game switches
    // colours, it never blends them.
    final color = Palette.game[(t * 4).floor() % Palette.game.length];

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, floor + radius * 0.5),
        width: radius * 2.4 * (0.5 + t * 0.6),
        height: radius * 0.5,
      ),
      Paint()..color = Palette.textMuted.withValues(alpha: 0.12 + t * 0.12),
    );
    canvas.drawCircle(
      Offset(size.width / 2, y),
      // Squashes very slightly at the floor. Any more reads as a rubber ball.
      radius * (1 - 0.08 * pow(t, 6)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BouncingBallPainter old) => old.t != t;
}
