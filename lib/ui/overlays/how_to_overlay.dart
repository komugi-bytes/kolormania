import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/game_variant.dart';
import '../../app/typography.dart';
import '../../game/color_switch_game.dart';
import '../../game/identity/identity_painter.dart';
import '../../l10n/l10n.dart';
import '../responsive_layout.dart';
import '../widgets/widgets.dart';

/// Screen 3: the whole rulebook, in three moving pictures.
///
/// Deliberately wordless where it can be. The first ten seconds of the game have
/// to teach the colour rule without text (§1), and this screen is the same idea
/// with a pause button on it: each card animates the thing it describes, and the
/// one line of copy underneath is a caption, not an explanation.
///
/// Reaching this screen at all counts as seeing the tutorial, so it never
/// auto-opens twice — including if the player backs out on the first card.
class HowToOverlay extends StatefulWidget {
  const HowToOverlay({required this.game, super.key});

  final ColorSwitchGame game;

  @override
  State<HowToOverlay> createState() => _HowToOverlayState();
}

class _HowToOverlayState extends State<HowToOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  final PageController _pages = PageController();

  int _page = 0;

  @override
  void initState() {
    super.initState();
    // Marked on arrival rather than on exit: a player who taps straight past
    // this has still been offered it, and re-opening it uninvited on the next
    // launch is the more annoying failure.
    widget.game.settings.markTutorialSeen();
  }

  @override
  void dispose() {
    _pages.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final variant = widget.game.variant;
    final cards = [
      (title: l10n.tutorialJumpTitle, body: l10n.tutorialJumpBody),
      (
        title: switch (variant) {
          GameVariant.colorFun => l10n.tutorialMatchTitle,
          GameVariant.fruitFun => l10n.fruitTutorialMatchTitle,
          GameVariant.shapeFun => l10n.shapeTutorialMatchTitle,
          GameVariant.candyFun => l10n.candyTutorialMatchTitle,
          GameVariant.animalFun => l10n.animalTutorialMatchTitle,
          GameVariant.gemFun => l10n.gemTutorialMatchTitle,
          GameVariant.spaceFun => l10n.spaceTutorialMatchTitle,
        },
        body: switch (variant) {
          GameVariant.colorFun => l10n.tutorialMatchBody,
          GameVariant.fruitFun => l10n.fruitTutorialMatchBody,
          GameVariant.shapeFun => l10n.shapeTutorialMatchBody,
          GameVariant.candyFun => l10n.candyTutorialMatchBody,
          GameVariant.animalFun => l10n.animalTutorialMatchBody,
          GameVariant.gemFun => l10n.gemTutorialMatchBody,
          GameVariant.spaceFun => l10n.spaceTutorialMatchBody,
        },
      ),
      (
        title: switch (variant) {
          GameVariant.colorFun => l10n.tutorialSwitcherTitle,
          GameVariant.fruitFun => l10n.fruitTutorialSwitcherTitle,
          GameVariant.shapeFun => l10n.shapeTutorialSwitcherTitle,
          GameVariant.candyFun => l10n.candyTutorialSwitcherTitle,
          GameVariant.animalFun => l10n.animalTutorialSwitcherTitle,
          GameVariant.gemFun => l10n.gemTutorialSwitcherTitle,
          GameVariant.spaceFun => l10n.spaceTutorialSwitcherTitle,
        },
        body: switch (variant) {
          GameVariant.colorFun => l10n.tutorialSwitcherBody,
          GameVariant.fruitFun => l10n.fruitTutorialSwitcherBody,
          GameVariant.shapeFun => l10n.shapeTutorialSwitcherBody,
          GameVariant.candyFun => l10n.candyTutorialSwitcherBody,
          GameVariant.animalFun => l10n.animalTutorialSwitcherBody,
          GameVariant.gemFun => l10n.gemTutorialSwitcherBody,
          GameVariant.spaceFun => l10n.spaceTutorialSwitcherBody,
        },
      ),
    ];
    final isLast = _page == cards.length - 1;
    final layout = AppResponsiveLayout.fromConstraints(
      BoxConstraints.tight(MediaQuery.sizeOf(context)),
    );

    return OverlayScrim(
      padding:
          layout.isCompact
              ? const EdgeInsets.symmetric(horizontal: 24, vertical: 32)
              : layout.pagePadding,
      child: OverlayPanel(
        maxWidth: layout.isCompact ? 420 : 720,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: layout.isCompact ? 260 : 340,
              child: PageView.builder(
                controller: _pages,
                itemCount: cards.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder:
                    (context, index) => _Card(
                      title: cards[index].title,
                      body: cards[index].body,
                      clock: _clock,
                      index: index,
                      variant: variant,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            _Dots(count: cards.length, active: _page),
            const SizedBox(height: 20),
            PrimaryButton(
              label: isLast ? l10n.play : l10n.next,
              icon: isLast ? Icons.play_arrow_rounded : null,
              onPressed: () {
                if (isLast) {
                  widget.game.startRun();
                } else {
                  _pages.nextPage(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: widget.game.toMenu,
              child: Text(l10n.backToMenu),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.body,
    required this.clock,
    required this.index,
    required this.variant,
  });

  final String title;
  final String body;
  final Animation<double> clock;
  final int index;
  final GameVariant variant;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: AnimatedBuilder(
            animation: clock,
            builder:
                (context, _) => CustomPaint(
                  size: Size.infinite,
                  painter: _CardPainter(
                    t: clock.value,
                    index: index,
                    variant: variant,
                  ),
                ),
          ),
        ),
        const SizedBox(height: 14),
        Text(title, textAlign: TextAlign.center, style: AppType.title),
        const SizedBox(height: 6),
        Text(
          body,
          textAlign: TextAlign.center,
          style: AppType.body.copyWith(color: Palette.textMuted, fontSize: 14),
        ),
      ],
    );
  }
}

/// One painter for all three cards, switched on [index].
///
/// Keeping them together is what guarantees the ball is drawn the same size and
/// the same way on every card — three separate painters drift apart, and a
/// tutorial whose ball does not look like the game's ball teaches the wrong
/// thing.
class _CardPainter extends CustomPainter {
  const _CardPainter({
    required this.t,
    required this.index,
    required this.variant,
  });

  /// 0..1, looping.
  final double t;
  final int index;
  final GameVariant variant;

  static const double _ball = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    switch (index) {
      case 0:
        _paintJump(canvas, size, center);
      case 1:
        _paintMatch(canvas, size, center);
      default:
        _paintSwitcher(canvas, size, center);
    }
  }

  void _paintJump(Canvas canvas, Size size, Offset center) {
    // A full parabola per loop: up on the first half, down on the second.
    final arc = 1 - (2 * t - 1) * (2 * t - 1);
    final y = size.height * 0.78 - arc * size.height * 0.5;
    final ball = Offset(center.dx, y);

    // The tap ripple fires at the bottom of the arc, where the jump starts.
    final tapPhase = (t < 0.12) ? t / 0.12 : null;
    if (tapPhase != null) {
      canvas.drawCircle(
        Offset(center.dx, size.height * 0.78),
        _ball + tapPhase * 26,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Palette.text.withValues(alpha: 0.5 * (1 - tapPhase)),
      );
    }

    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.9),
      Offset(size.width * 0.8, size.height * 0.9),
      Paint()
        ..strokeWidth = 2
        ..color = Palette.textMuted.withValues(alpha: 0.25),
    );
    _paintPlayer(canvas, ball, 1);
  }

  void _paintMatch(Canvas canvas, Size size, Offset center) {
    const radius = 58.0;
    // Rotates so that the cyan arc is at the bottom exactly when the ball
    // arrives there — the card is showing a *successful* pass, not a random one.
    final rotation = t * 2 * pi;
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..isAntiAlias = true;
    const sweep = pi / 2;
    for (var i = 0; i < 4; i++) {
      paint.color = variant.color(i);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        rotation + i * sweep,
        sweep,
        false,
        paint,
      );
      if (variant.config.paintsIdentityGlyph) {
        IdentityPainter.paint(
          canvas,
          variant: variant,
          center:
              center +
              Offset.fromDirection(rotation + (i + 0.5) * sweep, radius),
          radius: 5.5,
          identityIndex: i,
        );
      }
    }

    // The ball climbs the column and stops in the hollow centre, which is the
    // safe place the card is pointing at.
    final y = size.height * 0.95 - t * size.height * 0.45;
    _paintPlayer(canvas, Offset(center.dx, y), 1);
  }

  void _paintSwitcher(Canvas canvas, Size size, Offset center) {
    const discRadius = 20.0;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(t * 2 * pi);
    canvas.drawCircle(
      Offset.zero,
      discRadius,
      Paint()
        ..shader = SweepGradient(
          // Closing repeat of the first colour, so violet meets rose in a blend
          // rather than a seam — same construction as the real component.
          colors: [...variant.gameColors, variant.gameColors.first],
        ).createShader(
          Rect.fromCircle(center: Offset.zero, radius: discRadius),
        ),
    );
    canvas.restore();
    canvas.drawCircle(
      center,
      discRadius * 0.42,
      Paint()..color = Palette.surface,
    );
    if (variant.config.paintsIdentityGlyph) {
      for (var i = 0; i < variant.gameColors.length; i++) {
        IdentityPainter.paint(
          canvas,
          variant: variant,
          center:
              center +
              Offset.fromDirection(t * 2 * pi + i * pi / 2, discRadius * 0.72),
          radius: 5,
          identityIndex: i,
        );
      }
    }

    // Ball rises through the disc and comes out the other side a new colour.
    final y = size.height * 0.92 - t * size.height * 0.72;
    final passed = y < center.dy;
    _paintPlayer(canvas, Offset(center.dx, y), passed ? 3 : 1);
  }

  void _paintPlayer(Canvas canvas, Offset center, int identityIndex) {
    if (variant.config.paintsIdentityGlyph) {
      IdentityPainter.paint(
        canvas,
        variant: variant,
        center: center,
        radius: _ball,
        identityIndex: identityIndex,
      );
    } else {
      canvas.drawCircle(
        center,
        _ball,
        Paint()..color = variant.color(identityIndex),
      );
    }
  }

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.t != t || old.index != index || old.variant != variant;
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 20 : 7,
            height: 7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: i == active ? Palette.text : Palette.textMuted,
            ),
          ),
      ],
    );
  }
}
