import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// Elver brand mark: two hands forming a negative-space heart.
class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _BrandMarkPainter(),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  // Final icon geometry (2026-12-26): symmetric hands, negative-space
  // heart, both hands amber #F2A93B at the fingertips grading to deep
  // orange #E76F2E at the wrists. Same curves as
  // tool/gen_elver_icons.py / tool/elver-icon.svg.
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Base geometry is a wide, short band (91% x 50%); stretch
    // vertically so the mark fills its box like the launcher icon
    // (tool/gen_elver_icons.py sx=0.86, sy=1.36).
    canvas.translate(w / 2, h / 2);
    canvas.scale(0.86, 1.36);
    canvas.translate(-w / 2, -h / 2);
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE76F2E), Color(0xFFF2A93B), Color(0xFFE76F2E)],
        stops: [0, 0.5, 1],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    final left = Path()
      ..moveTo(0.045 * w, 0.405 * h)
      ..cubicTo(0.130 * w, 0.395 * h, 0.190 * w, 0.365 * h, 0.245 * w, 0.325 * h)
      ..cubicTo(0.285 * w, 0.285 * h, 0.325 * w, 0.255 * h, 0.360 * w, 0.250 * h)
      ..cubicTo(0.378 * w, 0.248 * h, 0.382 * w, 0.268 * h, 0.372 * w, 0.292 * h)
      ..cubicTo(0.360 * w, 0.320 * h, 0.348 * w, 0.340 * h, 0.338 * w, 0.355 * h)
      ..cubicTo(0.375 * w, 0.310 * h, 0.410 * w, 0.278 * h, 0.438 * w, 0.272 * h)
      ..cubicTo(0.456 * w, 0.270 * h, 0.460 * w, 0.292 * h, 0.448 * w, 0.318 * h)
      ..cubicTo(0.436 * w, 0.342 * h, 0.425 * w, 0.358 * h, 0.416 * w, 0.370 * h)
      ..cubicTo(0.445 * w, 0.332 * h, 0.485 * w, 0.352 * h, 0.496 * w, 0.395 * h)
      ..cubicTo(0.501 * w, 0.418 * h, 0.486 * w, 0.436 * h, 0.465 * w, 0.433 * h)
      ..cubicTo(0.420 * w, 0.426 * h, 0.392 * w, 0.460 * h, 0.388 * w, 0.515 * h)
      ..cubicTo(0.385 * w, 0.565 * h, 0.400 * w, 0.600 * h, 0.428 * w, 0.620 * h)
      ..cubicTo(0.458 * w, 0.636 * h, 0.480 * w, 0.650 * h, 0.492 * w, 0.662 * h)
      ..cubicTo(0.498 * w, 0.674 * h, 0.488 * w, 0.684 * h, 0.474 * w, 0.680 * h)
      ..cubicTo(0.420 * w, 0.662 * h, 0.355 * w, 0.645 * h, 0.285 * w, 0.638 * h)
      ..cubicTo(0.200 * w, 0.630 * h, 0.115 * w, 0.628 * h, 0.045 * w, 0.630 * h)
      ..cubicTo(0.045 * w, 0.630 * h, 0.045 * w, 0.405 * h, 0.045 * w, 0.405 * h)
      ..close();
    final right = Path()
      ..moveTo(0.955 * w, 0.595 * h)
      ..cubicTo(0.870 * w, 0.605 * h, 0.810 * w, 0.635 * h, 0.755 * w, 0.675 * h)
      ..cubicTo(0.715 * w, 0.715 * h, 0.675 * w, 0.745 * h, 0.640 * w, 0.750 * h)
      ..cubicTo(0.622 * w, 0.752 * h, 0.618 * w, 0.732 * h, 0.628 * w, 0.708 * h)
      ..cubicTo(0.640 * w, 0.680 * h, 0.652 * w, 0.660 * h, 0.662 * w, 0.645 * h)
      ..cubicTo(0.625 * w, 0.690 * h, 0.590 * w, 0.722 * h, 0.562 * w, 0.728 * h)
      ..cubicTo(0.544 * w, 0.730 * h, 0.540 * w, 0.708 * h, 0.552 * w, 0.682 * h)
      ..cubicTo(0.564 * w, 0.658 * h, 0.575 * w, 0.642 * h, 0.584 * w, 0.630 * h)
      ..cubicTo(0.555 * w, 0.668 * h, 0.515 * w, 0.648 * h, 0.504 * w, 0.605 * h)
      ..cubicTo(0.499 * w, 0.582 * h, 0.514 * w, 0.564 * h, 0.535 * w, 0.567 * h)
      ..cubicTo(0.580 * w, 0.574 * h, 0.608 * w, 0.540 * h, 0.612 * w, 0.485 * h)
      ..cubicTo(0.615 * w, 0.435 * h, 0.600 * w, 0.400 * h, 0.572 * w, 0.380 * h)
      ..cubicTo(0.542 * w, 0.364 * h, 0.520 * w, 0.350 * h, 0.508 * w, 0.338 * h)
      ..cubicTo(0.502 * w, 0.326 * h, 0.512 * w, 0.316 * h, 0.526 * w, 0.320 * h)
      ..cubicTo(0.580 * w, 0.338 * h, 0.645 * w, 0.355 * h, 0.715 * w, 0.362 * h)
      ..cubicTo(0.800 * w, 0.370 * h, 0.885 * w, 0.372 * h, 0.955 * w, 0.370 * h)
      ..cubicTo(0.955 * w, 0.370 * h, 0.955 * w, 0.595 * h, 0.955 * w, 0.595 * h)
      ..close();
    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
    // Simplified finger separation lines, punched in the mark's
    // background tone so they read on light and dark surfaces.
    final linePaint = Paint()
      ..color = const Color(0xFF07231F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.008
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(0.345 * w, 0.360 * h)
        ..cubicTo(0.330 * w, 0.395 * h, 0.318 * w, 0.425 * h, 0.310 * w, 0.450 * h),
      linePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.422 * w, 0.378 * h)
        ..cubicTo(0.405 * w, 0.410 * h, 0.395 * w, 0.438 * h, 0.390 * w, 0.462 * h),
      linePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.655 * w, 0.640 * h)
        ..cubicTo(0.670 * w, 0.605 * h, 0.682 * w, 0.575 * h, 0.690 * w, 0.550 * h),
      linePaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.578 * w, 0.622 * h)
        ..cubicTo(0.595 * w, 0.590 * h, 0.605 * w, 0.562 * h, 0.610 * w, 0.538 * h),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) => false;
}

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color textColor;

  const AppLogo({
    super.key,
    this.size = 64,
    this.showText = true,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF07231F),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Center(child: BrandMark(size: size * 0.95)),
    );

    if (!showText) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Elver',
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              AppLocalizations.of(context)!.appSlogan,
              style: TextStyle(
                fontSize: size * 0.2,
                color: textColor.withOpacity(0.85),
                fontWeight: FontWeight.w500,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}