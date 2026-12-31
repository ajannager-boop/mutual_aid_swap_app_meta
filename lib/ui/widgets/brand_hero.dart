import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../screens/invite_screen.dart';
import 'app_logo.dart';

/// Direction D brand pieces shared by language, login and
/// onboarding: logo row, headline with orange underline stroke,
/// painterly neighbourhood illustration, invite QR card.

const brandIllustrationAsset = 'assets/images/elver-neighbourhood.webp';

class BrandLogoRow extends StatelessWidget {
  final double size;
  const BrandLogoRow({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: size),
        const SizedBox(width: 10),
        Text(
          'Elver',
          style: TextStyle(
            fontSize: size * 0.72,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: dark ? AppColors.darkText : AppColors.primary,
          ),
        ),
      ],
    );
  }
}

/// Headline with the orange brush underline under its last line.
class BrandHeadline extends StatelessWidget {
  final String text;
  final double fontSize;
  final TextAlign align;
  const BrandHeadline({
    super.key,
    required this.text,
    this.fontSize = 34,
    this.align = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final lines = text.split('\n');
    final style = TextStyle(
      fontSize: fontSize,
      height: 1.12,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.6,
      color: dark ? AppColors.darkText : AppColors.primary,
    );
    return Column(
      crossAxisAlignment: align == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          Text(lines[i], textAlign: align, style: style),
          if (i == lines.length - 1)
            Container(
              margin: const EdgeInsets.only(top: 6),
              width: fontSize * 3.4,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
        ],
      ],
    );
  }
}

class BrandIllustration extends StatelessWidget {
  final double height;
  const BrandIllustration({super.key, this.height = 210});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Image.asset(
        brandIllustrationAsset,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        // Keep the neighbours/groceries group (left-center) in
        // frame when the wide asset is cropped on phones.
        alignment: const Alignment(-0.35, 0),
        semanticLabel: AppLocalizations.of(context)!.appSlogan,
      ),
    );
  }
}

/// Sage invite card; opens the existing InviteScreen (QR + link).
class InviteQrCard extends StatelessWidget {
  const InviteQrCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = AppColors.isDark(context);
    return Material(
      color: dark ? AppColors.darkSurface : AppColors.sage,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const InviteScreen()),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(builder: (context, constraints) {
            final iconBox = Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.qr_code_2_rounded,
                  color: Colors.white, size: 28),
            );
            final title = Text(
              l10n.inviteFriends,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textOf(context),
              ),
            );
            final subtitle = Text(
              l10n.inviteSubtitle,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.mutedOf(context),
              ),
            );
            final chevron = Icon(Icons.chevron_right_rounded,
                color: AppColors.mutedOf(context));
            // Desktop left rail is ~196 wide: side-by-side squeezed
            // the title into mid-word breaks, so stack there.
            if (constraints.maxWidth < 280) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [iconBox, const Spacer(), chevron]),
                  const SizedBox(height: 12),
                  title,
                  const SizedBox(height: 2),
                  subtitle,
                ],
              );
            }
            return Row(
              children: [
                iconBox,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title,
                      const SizedBox(height: 2),
                      subtitle,
                    ],
                  ),
                ),
                chevron,
              ],
            );
          }),
        ),
      ),
    );
  }
}
