import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

/// Özel çizim marka ikonu (kalp formu).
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
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(w * 0.5, h * 0.88)
      ..cubicTo(w * 0.08, h * 0.56, w * 0.04, h * 0.24, w * 0.28, h * 0.16)
      ..cubicTo(w * 0.42, h * 0.11, w * 0.5, h * 0.26, w * 0.5, h * 0.34)
      ..cubicTo(w * 0.5, h * 0.26, w * 0.58, h * 0.11, w * 0.72, h * 0.16)
      ..cubicTo(w * 0.96, h * 0.24, w * 0.92, h * 0.56, w * 0.5, h * 0.88)
      ..close();
    canvas.drawPath(path, paint);

    final highlight = Paint()..color = Colors.white.withOpacity(0.85);
    canvas.drawCircle(Offset(w * 0.36, h * 0.34), w * 0.075, highlight);

    // Amber accent: the second person in the exchange.
    final accent = Paint()..color = const Color(0xFFFFA726);
    canvas.drawCircle(Offset(w * 0.80, h * 0.20), w * 0.085, accent);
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
              'Paylaş',
              style: TextStyle(
                fontSize: size * 0.42,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: 0.2,
              ),
            ),
            Text(
              AppLocalizations.of(context)!.communityNetwork,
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