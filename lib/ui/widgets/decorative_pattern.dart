import 'package:flutter/material.dart';

/// Başlıklarda / arka planlarda kullanılan yumuşak dekoratif desen.
class DecorativePattern extends StatelessWidget {
  final double opacity;

  const DecorativePattern({super.key, this.opacity = 0.10});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _PatternPainter(opacity),
        size: Size.infinite,
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final double opacity;

  _PatternPainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final fill = Paint()..color = Colors.white.withOpacity(opacity * 0.55);

    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.08),
      size.width * 0.26,
      stroke,
    );
    canvas.drawCircle(
      Offset(size.width * 0.80, size.height * 0.90),
      size.width * 0.18,
      fill,
    );
    canvas.drawCircle(
      Offset(size.width * 0.03, size.height * 0.95),
      size.width * 0.14,
      stroke,
    );

    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(
          size.width * 0.10 + i * 16,
          size.height * 0.14 + (i.isEven ? 0 : 12),
        ),
        2.2,
        fill,
      );
    }

    // Concentric echo of the big ring + warm amber sparks: the
    // brand's amber dot from the heart mark, scattered lightly.
    canvas.drawCircle(
      Offset(size.width * 0.94, size.height * 0.08),
      size.width * 0.19,
      stroke,
    );
    final amber = Paint()
      ..color = const Color(0xFFF2A93B).withOpacity(opacity * 2.2);
    for (final (fx, fy, r) in [
      (0.16, 0.30, 3.0),
      (0.86, 0.42, 2.4),
      (0.62, 0.16, 2.0),
      (0.30, 0.82, 2.6),
    ]) {
      canvas.drawCircle(Offset(size.width * fx, size.height * fy), r, amber);
    }
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}