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
  // Icon geometry (2026-12-26): hand outlines contour-traced from
  // the approved reference render (previous hand-coded beziers had
  // stubby fingers / unclear heart). Same points as
  // tool/gen_elver_icons.py and tool/elver-icon.svg; coordinates
  // are canvas fractions, wrists crop at the edges so the heart
  // fills the mark. Uniform scale only, no anisotropic stretch.
  Path _smoothPath(List<Offset> pts, double w, double h) {
    Offset at(Offset p) => Offset(p.dx * w, p.dy * h);
    Offset mid(Offset a, Offset b) =>
        Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final path = Path();
    final start = mid(pts.last, pts.first);
    path.moveTo(start.dx * w, start.dy * h);
    for (var i = 0; i < pts.length; i++) {
      final control = at(pts[i]);
      final end = mid(pts[i], pts[(i + 1) % pts.length]);
      path.quadraticBezierTo(control.dx, control.dy, end.dx * w, end.dy * h);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE76F2E), Color(0xFFF2A93B), Color(0xFFE76F2E)],
        stops: [0, 0.5, 1],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    final left = _smoothPath(const [
      Offset(0.3550, 0.2648),
      Offset(0.3790, 0.2688),
      Offset(0.4515, 0.3060),
      Offset(0.4717, 0.3271),
      Offset(0.4788, 0.3473),
      Offset(0.4022, 0.3060),
      Offset(0.3901, 0.3020),
      Offset(0.3670, 0.3020),
      Offset(0.3015, 0.3422),
      Offset(0.2713, 0.3644),
      Offset(0.2693, 0.3724),
      Offset(0.2764, 0.3735),
      Offset(0.3599, 0.3211),
      Offset(0.3892, 0.3171),
      Offset(0.4697, 0.3564),
      Offset(0.4979, 0.3997),
      Offset(0.5130, 0.4329),
      Offset(0.4999, 0.4429),
      Offset(0.4808, 0.4429),
      Offset(0.4576, 0.4288),
      Offset(0.4365, 0.4006),
      Offset(0.3841, 0.3875),
      Offset(0.3248, 0.4399),
      Offset(0.3086, 0.4671),
      Offset(0.3006, 0.4902),
      Offset(0.3006, 0.5204),
      Offset(0.3066, 0.5446),
      Offset(0.3228, 0.5758),
      Offset(0.3408, 0.5950),
      Offset(0.3730, 0.6130),
      Offset(0.4344, 0.6332),
      Offset(0.4637, 0.6513),
      Offset(0.4837, 0.6735),
      Offset(0.4919, 0.6895),
      Offset(0.4939, 0.7168),
      Offset(0.4908, 0.7237),
      Offset(0.4858, 0.7288),
      Offset(0.4737, 0.7299),
      Offset(0.4274, 0.7066),
      Offset(0.3337, 0.6825),
      Offset(0.2633, 0.6805),
      Offset(0.2039, 0.6835),
      Offset(0.1275, 0.6684),
      Offset(0.1062, 0.6684),
      Offset(0.0489, 0.6866),
      Offset(-0.0900, 0.7490),
      Offset(-0.0900, 0.5366),
      Offset(-0.0034, 0.5104),
      Offset(0.0409, 0.4882),
      Offset(0.1646, 0.3593),
      Offset(0.2684, 0.2829),
      Offset(0.2895, 0.2749),
      Offset(0.3035, 0.2769),
      Offset(0.2382, 0.3242),
      Offset(0.2351, 0.3333),
      Offset(0.2422, 0.3342),
      Offset(0.3268, 0.2769),
      Offset(0.3539, 0.2658),
    ], w, h);
    final right = _smoothPath(const [
      Offset(1.0887, 0.2305),
      Offset(1.0907, 0.4449),
      Offset(0.9800, 0.4751),
      Offset(0.9469, 0.4893),
      Offset(0.9196, 0.5124),
      Offset(0.8381, 0.6231),
      Offset(0.7676, 0.6886),
      Offset(0.7434, 0.7017),
      Offset(0.7756, 0.6664),
      Offset(0.7756, 0.6604),
      Offset(0.7687, 0.6594),
      Offset(0.7083, 0.7188),
      Offset(0.5935, 0.7590),
      Offset(0.5834, 0.7570),
      Offset(0.5845, 0.7539),
      Offset(0.6750, 0.7117),
      Offset(0.6992, 0.6956),
      Offset(0.7656, 0.6272),
      Offset(0.7656, 0.6211),
      Offset(0.7585, 0.6201),
      Offset(0.6992, 0.6785),
      Offset(0.6720, 0.6986),
      Offset(0.5865, 0.7388),
      Offset(0.5330, 0.7690),
      Offset(0.5159, 0.7690),
      Offset(0.5070, 0.7519),
      Offset(0.5110, 0.7379),
      Offset(0.5290, 0.7359),
      Offset(0.5874, 0.6976),
      Offset(0.6569, 0.6594),
      Offset(0.7283, 0.5859),
      Offset(0.7283, 0.5799),
      Offset(0.7214, 0.5788),
      Offset(0.6549, 0.6443),
      Offset(0.5774, 0.6886),
      Offset(0.5241, 0.7248),
      Offset(0.5130, 0.7268),
      Offset(0.5039, 0.7117),
      Offset(0.5050, 0.6946),
      Offset(0.5110, 0.6815),
      Offset(0.5301, 0.6594),
      Offset(0.6056, 0.6030),
      Offset(0.6680, 0.5295),
      Offset(0.6961, 0.4792),
      Offset(0.7032, 0.4389),
      Offset(0.7002, 0.4178),
      Offset(0.6921, 0.4027),
      Offset(0.6750, 0.3886),
      Offset(0.6639, 0.3846),
      Offset(0.6187, 0.3846),
      Offset(0.5885, 0.4087),
      Offset(0.5552, 0.4208),
      Offset(0.5352, 0.4208),
      Offset(0.5241, 0.4168),
      Offset(0.5110, 0.4037),
      Offset(0.5110, 0.3926),
      Offset(0.5441, 0.3655),
      Offset(0.5794, 0.3271),
      Offset(0.6036, 0.3151),
      Offset(0.7112, 0.2909),
      Offset(0.7454, 0.2909),
      Offset(0.8421, 0.3071),
      Offset(0.8854, 0.3051),
      Offset(1.0878, 0.2315),
    ], w, h);
    // Wrist points sit outside the canvas (x -0.09..1.09) so the
    // heart fills the mark; clip so they crop at the mark bounds
    // instead of painting over the surrounding chip.
    canvas.clipRect(Offset.zero & size);
    canvas.drawPath(left, paint);
    canvas.drawPath(right, paint);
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

    // Long slogans (DE/NL) at large text scale overflowed narrow
    // screens; the lockup scales down as one piece instead.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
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
      ),
    );
  }
}
