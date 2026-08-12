import 'package:flutter/widgets.dart';

import '../../app/typography.dart';

/// An integer that tweens to its new value — score tallies, star balance.
///
/// Every retarget starts from the *currently displayed* number rather than from
/// the previous widget value, so stars ticking up one at a time while an
/// animation is still running never snaps backwards. Set [duration] to
/// [Duration.zero] for an instant, non-animated readout.
class AnimatedCounter extends StatefulWidget {
  const AnimatedCounter({
    required this.value,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.textAlign,
    super.key,
  });

  final int value;
  final Duration duration;
  final Curve curve;

  /// Defaults to [AppType.display]; pass a smaller style for chips.
  final TextStyle? style;

  final String prefix;
  final String suffix;
  final TextAlign? textAlign;

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  late CurvedAnimation _curved = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );

  late Animation<int> _tween = _to(widget.value, from: widget.value);

  Animation<int> _to(int target, {required int from}) =>
      IntTween(begin: from, end: target).animate(_curved);

  @override
  void didUpdateWidget(AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    final from = _tween.value;
    if (oldWidget.curve != widget.curve) {
      _curved.dispose();
      _curved = CurvedAnimation(parent: _controller, curve: widget.curve);
    } else if (oldWidget.value == widget.value) {
      return;
    }
    _tween = _to(widget.value, from: from);
    if (widget.duration == Duration.zero) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tween,
      builder:
          (context, _) => Text(
            '${widget.prefix}${_tween.value}${widget.suffix}',
            textAlign: widget.textAlign,
            style: widget.style ?? AppType.display,
          ),
    );
  }
}
