import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Yükleme sırasında gösterilen iskelet (shimmer) kart.
class ShimmerCard extends StatefulWidget {
  const ShimmerCard({super.key});

  @override
  State<ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.softOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = 0.45 + _controller.value * 0.45;
        Widget bar(double w, double h) => Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: base.withOpacity(t),
                borderRadius: BorderRadius.circular(8),
              ),
            );

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 132,
                height: 150,
                decoration: BoxDecoration(
                  color: base.withOpacity(t),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(150, 16),
                    const SizedBox(height: 10),
                    bar(double.infinity, 12),
                    const SizedBox(height: 6),
                    bar(180, 12),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
