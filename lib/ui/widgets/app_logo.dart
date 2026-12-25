import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// Elver brand mark: two hands forming a negative-space heart.
class BrandMark extends StatelessWidget {
  final double size;
  final Color color;

  const BrandMark({
    super.key,
    this.size = 32,
    this.color = const Color(0xFF00897B),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _BrandMarkPainter(color),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  final Color color;

  _BrandMarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Two hands (amber giver, teal receiver) forming a
    // negative-space heart — same geometry as the launcher icon
    // (tool/elver-icon.svg).
    const leftHand = <Offset>[
      Offset(0.015, 0.70), Offset(0.015, 0.53), Offset(0.125, 0.50),
      Offset(0.235, 0.38), Offset(0.35, 0.285), Offset(0.38, 0.29),
      Offset(0.31, 0.375), Offset(0.415, 0.305), Offset(0.445, 0.315),
      Offset(0.36, 0.405), Offset(0.47, 0.345), Offset(0.495, 0.365),
      Offset(0.40, 0.45), Offset(0.36, 0.52), Offset(0.365, 0.585),
      Offset(0.45, 0.60), Offset(0.465, 0.635), Offset(0.385, 0.655),
      Offset(0.265, 0.645), Offset(0.145, 0.68),
    ];
    Path handPath(List<Offset> pts) {
      final path = Path()..moveTo(pts.first.dx * w, pts.first.dy * h);
      for (final p in pts.skip(1)) {
        path.lineTo(p.dx * w, p.dy * h);
      }
      return path..close();
    }

    canvas.drawPath(
      handPath(leftHand),
      Paint()..color = const Color(0xFFFFA726),
    );
    canvas.drawPath(
      handPath([
        for (final p in leftHand) Offset(1 - p.dx + 0.07, 1 - p.dy),
      ]),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) =>
      oldDelegate.color != color;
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Center(child: BrandMark(size: size * 0.56)),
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