// kit-boundary: the app-wide widget kit, shared by every feature.
// kit-shape: a widget with its private parts kept together.
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/tokens.dart';

/// The logo mark of Court Booking: a court seen from above with the letters C and B, in the
/// accent color.
class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.size = 64,
    this.decorative = false,
    this.color,
  });

  final double size;
  final bool decorative;

  /// Color of the drawing; without it the palette accent is used.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final drawing = ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: LogoMarkPainter(color: color ?? p.accentBase),
        ),
      ),
    );
    if (decorative) return drawing;
    return Semantics(
      label: AppLocalizations.of(context).appName,
      image: true,
      child: drawing,
    );
  }
}

/// Draws the court and the letters C and B of the [LogoMark] on a 64 grid scaled to the
/// available size, from the court of the Figma `Marca/Isotipo` component.
class LogoMarkPainter extends CustomPainter {
  const LogoMarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final e = size.width / 64;
    final thin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * e
      ..color = color;
    final thick = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5 * e
      ..strokeCap = StrokeCap.round
      ..color = color;

    final court = RRect.fromLTRBR(
      3 * e,
      3 * e,
      61 * e,
      61 * e,
      Radius.circular(14 * e),
    );
    canvas.drawRRect(court, thin);
    canvas.drawLine(Offset(3 * e, 32 * e), Offset(12 * e, 32 * e), thin);
    canvas.drawLine(Offset(52 * e, 32 * e), Offset(61 * e, 32 * e), thin);

    // The C is an arc open to the right; the B is a stem with two bowls.
    Rect disc(double x, double y, double r) =>
        Rect.fromCircle(center: Offset(x * e, y * e), radius: r * e);
    final letterC = Path()..addArc(disc(28.5, 32, 11.5), _rad(-55), _rad(-250));
    final letterB = Path()
      ..moveTo(41.5 * e, 20.5 * e)
      ..lineTo(41.5 * e, 43.5 * e)
      ..moveTo(41.5 * e, 20.5 * e)
      ..lineTo(43.5 * e, 20.5 * e)
      ..arcTo(disc(43.5, 26.25, 5.75), _rad(-90), _rad(180), false)
      ..lineTo(41.5 * e, 32 * e)
      ..moveTo(41.5 * e, 32 * e)
      ..lineTo(43.5 * e, 32 * e)
      ..arcTo(disc(43.5, 37.75, 5.75), _rad(-90), _rad(180), false)
      ..lineTo(41.5 * e, 43.5 * e);
    thick.strokeJoin = StrokeJoin.round;
    canvas.drawPath(letterC, thick);
    canvas.drawPath(letterB, thick);
  }

  @override
  bool shouldRepaint(LogoMarkPainter oldDelegate) => oldDelegate.color != color;
}

double _rad(double degrees) => degrees * math.pi / 180;
