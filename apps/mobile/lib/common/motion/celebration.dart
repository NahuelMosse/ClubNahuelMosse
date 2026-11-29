// kit-boundary: the app-wide widget kit, shared by every feature.
// kit-shape: a widget with its private parts kept together.
// kit-shape: the widget and its State are a single Flutter piece
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/tokens.dart';
import 'fade_in.dart';
import 'timings.dart';

/// The celebration of the confirmed booking: sparks that pop around the [center], the
/// [cheer] that grows below and, after that, the [receipt]. Runs once.
class Celebration extends StatefulWidget {
  const Celebration({
    super.key,
    required this.center,
    required this.cheer,
    required this.receipt,
  });

  final Widget center;
  final Widget cheer;
  final Widget receipt;

  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration>
    with SingleTickerProviderStateMixin {
  static const _total = Duration(milliseconds: 2300);
  static const _sparksStart = Duration(milliseconds: 370);
  static const _sparksDuration = Duration(milliseconds: 450);
  static const _cheerStart = Duration(milliseconds: 420);
  static const _cheerDuration = Duration(milliseconds: 500);
  static const _receiptStart = Duration(milliseconds: 870);
  static const _receiptDuration = Duration(milliseconds: 700);
  static const _side = 240.0;
  static const _radius = 108.0;

  late final _controller = AnimationController(vsync: this, duration: _total);
  bool _started = false;

  double _fraction(Duration d) => d.inMicroseconds / _total.inMicroseconds;

  Interval _span(
    Duration start,
    Duration duration, [
    Curve curve = Curves.linear,
  ]) => Interval(_fraction(start), _fraction(start + duration), curve: curve);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    startOnce(_controller, context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> get _spark => _controller.drive(
    TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0,
          end: 1.6,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 1,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.6,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 1,
      ),
    ]).chain(CurveTween(curve: _span(_sparksStart, _sparksDuration))),
  );

  /// The sparks and the [center], stacked.
  Widget _stage(Palette p) {
    final spark = _spark;
    return SizedBox(
      width: _side,
      height: _side,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < 8; i++)
            ExcludeSemantics(
              child: Transform.translate(
                offset: Offset.fromDirection(
                  i * math.pi / 4 + math.pi / 8,
                  _radius + (i.isEven ? 6 : -2),
                ),
                child: ScaleTransition(
                  scale: spark,
                  child: Container(
                    width: i.isEven ? 8 : 5,
                    height: i.isEven ? 8 : 5,
                    decoration: BoxDecoration(
                      color: p.accentBase,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          widget.center,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cheerScale = _controller.drive(
      Tween<double>(begin: 0.55, end: 1).chain(
        CurveTween(curve: _span(_cheerStart, _cheerDuration, AppMotion.bounce)),
      ),
    );
    final cheerOpacity = _controller.drive(
      CurveTween(
        curve: _span(
          _cheerStart,
          const Duration(milliseconds: 200),
          AppMotion.out,
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _stage(context.palette),
        const SizedBox(height: Spacing.s8),
        FadeTransition(
          opacity: cheerOpacity,
          alwaysIncludeSemantics: true,
          child: ScaleTransition(scale: cheerScale, child: widget.cheer),
        ),
        const SizedBox(height: Spacing.s12),
        FadeIn(
          delay: _receiptStart,
          duration: _receiptDuration,
          fromY: 24,
          child: widget.receipt,
        ),
      ],
    );
  }
}
