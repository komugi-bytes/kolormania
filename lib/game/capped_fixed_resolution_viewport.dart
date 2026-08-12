import 'dart:math';
import 'dart:ui';

import 'package:flame/camera.dart';
import 'package:flame/components.dart';

/// A fixed-resolution viewport that stops growing once the play lane is large
/// enough to read comfortably.
///
/// Flame's regular [FixedResolutionViewport] correctly preserves the rules of
/// the 400x800 world, but it also fills a portrait tablet from edge to edge.
/// Capping the physical aperture keeps obstacle timing and eye travel familiar
/// while leaving useful room for tablet and desktop chrome around the board.
class CappedFixedResolutionViewport extends FixedResolutionViewport {
  CappedFixedResolutionViewport({
    required super.resolution,
    this.maxPhysicalWidth = 480,
  });

  final double maxPhysicalWidth;

  @override
  void onLoad() {
    super.onLoad();
    _applyCap(findGame()!.canvasSize);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _applyCap(size);
  }

  void _applyCap(Vector2 canvasSize) {
    final scale = min(
      min(canvasSize.x, maxPhysicalWidth) / resolution.x,
      canvasSize.y / resolution.y,
    );
    size = resolution * scale;
    position.setValues(
      (canvasSize.x - size.x) / 2,
      (canvasSize.y - size.y) / 2,
    );
  }

  /// [FixedAspectRatioViewport] assumes its automatically calculated size when
  /// building its private clip rect. Applying a cap changes that size
  /// deliberately, so rebuild the clip in the viewport's top-left coordinate
  /// system; otherwise only the bottom-right quarter remains visible.
  @override
  void clip(Canvas canvas) =>
      canvas.clipRect(Rect.fromLTWH(0, 0, size.x, size.y), doAntiAlias: false);
}
