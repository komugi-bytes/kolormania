import 'dart:ui';

import '../../app/game_variant.dart';
import 'candy_painter.dart';
import 'fruit_painter.dart';
import 'animal_painter.dart';
import 'gem_painter.dart';
import 'shape_painter.dart';
import 'space_painter.dart';

/// Single rendering gateway for every non-colour identity set.
abstract final class IdentityPainter {
  static void paint(
    Canvas canvas, {
    required GameVariant variant,
    required Offset center,
    required double radius,
    required int identityIndex,
  }) {
    switch (variant.config.identityStyle) {
      case IdentityStyle.color:
        ShapePainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
      case IdentityStyle.fruit:
        FruitPainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
      case IdentityStyle.shape:
        ShapePainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
      case IdentityStyle.candy:
        CandyPainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
      case IdentityStyle.animal:
        AnimalPainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
      case IdentityStyle.gem:
        GemPainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
      case IdentityStyle.space:
        SpacePainter.paint(
          canvas,
          center: center,
          radius: radius,
          identityIndex: identityIndex,
        );
    }
  }
}
