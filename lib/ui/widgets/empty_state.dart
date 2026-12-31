import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Consistent empty/loading placeholder: soft brand disc, title,
/// hint, and an optional call to action so empty screens always
/// offer a next step instead of a dead end.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? hint;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.hint,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.18),
                  AppColors.amber.withOpacity(0.18),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Icon(icon, size: 38, color: AppColors.primaryOf(context)),
          ),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textOf(context))),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(hint!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.mutedOf(context))),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAction,
              icon: Icon(actionIcon ?? Icons.arrow_forward_rounded, size: 18),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
    // Short screens / large text scale: the fixed disc + texts +
    // CTA overflowed a bounded height (e.g. under the My
    // Listings filter chips at 320dp). Scroll when the height is
    // bounded; inside a sliver/list (unbounded) stay plain.
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxHeight.isFinite
          ? SingleChildScrollView(child: content)
          : content,
    );
  }
}
