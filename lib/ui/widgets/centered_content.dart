import 'package:flutter/material.dart';

/// Centres [child] in a column at most [maxWidth] wide so pushed
/// screens (detail, chat, settings, onboarding) do not stretch
/// edge-to-edge on tablet/desktop, matching the home centre
/// column (760) on wide layouts. No-op on phones.
class CenteredContent extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const CenteredContent({
    super.key,
    this.maxWidth = 760,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
