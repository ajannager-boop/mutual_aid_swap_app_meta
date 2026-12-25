import 'package:flutter/material.dart';
import 'listing_photo.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/request_model.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'category_style.dart';
import 'translatable_text.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onInterest;
  final VoidCallback? onTap;
  final bool showInterestButton;
  final String? matchLabel;
  final String? distanceLabel;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle; // null hides the heart (own listing)

  const RequestCard({
    super.key,
    required this.request,
    required this.onInterest,
    this.onTap,
    this.showInterestButton = true,
    this.matchLabel,
    this.distanceLabel,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(request.offerCategory);
    final daysLeft = request.expiresAt.difference(DateTime.now()).inDays;
    final l10n = AppLocalizations.of(context)!;
    final daysLabel = daysLeft < 0 ? l10n.expired : l10n.daysLeft(daysLeft + 1);
    final surface = AppColors.surfaceOf(context);
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final soft = AppColors.softOf(context);
    final isDark = AppColors.isDark(context);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : const Color(0xFF0F2E2A))
                  .withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'req-icon-${request.id}',
                  child: ListingPhoto(
                    request: request,
                    width: 52,
                    height: 52,
                    borderRadius: 16,
                    fallback: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: style.gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: style.color.withOpacity(0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                      child: Icon(style.icon, color: Colors.white, size: 26),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (DemoStore.instance.translateMessages)
                        TranslatableText(
                          original: request.title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: text,
                          ),
                          mutedColor: muted,
                          maxLines: 2,
                          showLoading: false,
                        )
                      else
                        Text(
                          request.title,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: text,
                          ),
                        ),
                      const SizedBox(height: 4),
                      if (DemoStore.instance.translateMessages)
                        TranslatableText(
                          original: request.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: muted,
                            height: 1.35,
                          ),
                          mutedColor: muted,
                          maxLines: 2,
                          showLoading: false,
                        )
                      else
                        Text(
                          request.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: muted,
                            height: 1.35,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 10,
                        runSpacing: 3,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.person_rounded, size: 13, color: muted),
                              const SizedBox(width: 4),
                              Text(
                                request.ownerName,
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                              if (request.ownerVerified) ...[
                                const SizedBox(width: 3),
                                Tooltip(
                                  message: l10n.verifiedBadge,
                                  child: const Icon(Icons.verified_rounded,
                                      size: 14, color: AppColors.primary),
                                ),
                              ],
                            ],
                          ),
                          if (distanceLabel != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.near_me_outlined,
                                    size: 13, color: muted),
                                const SizedBox(width: 2),
                                Text(distanceLabel!,
                                    style:
                                        TextStyle(fontSize: 12, color: muted)),
                              ],
                            ),
                          if (request.locationLabel.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.location_on_outlined,
                                    size: 13, color: muted),
                                const SizedBox(width: 2),
                                Text(
                                  request.countryCode.isEmpty
                                      ? request.locationLabel
                                      : '${request.locationLabel}, ${request.countryCode}',
                                  style:
                                      TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: soft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        daysLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: muted,
                        ),
                      ),
                    ),
                    if (onTap != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: muted,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            if (matchLabel != null) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(isDark ? 0.25 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      matchLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: request.isOffer
                        ? const Color(0xFFFF8F00)
                            .withOpacity(isDark ? 0.25 : 0.14)
                        : AppColors.primary
                            .withOpacity(isDark ? 0.25 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        request.isOffer
                            ? Icons.volunteer_activism_rounded
                            : Icons.front_hand_rounded,
                        size: 13,
                        color: request.isOffer
                            ? const Color(0xFFEF6C00)
                            : AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        request.isOffer ? l10n.badgeOffer : l10n.badgeRequest,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: request.isOffer
                              ? const Color(0xFFEF6C00)
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: style.color.withOpacity(isDark ? 0.22 : 0.10),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      request.subcategory.isEmpty
                          ? localizedCategory(context, request.offerCategory)
                          : localizedSkill(context, request.subcategory),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: style.color,
                      ),
                    ),
                  ),
                ),
                if (request.isGroup) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.primary
                          .withOpacity(isDark ? 0.25 : 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.groups_rounded,
                            size: 13, color: AppColors.primary),
                        const SizedBox(width: 5),
                        Text(
                          request.isFull
                              ? l10n.fullBadge
                              : '${request.acceptedCount}/${request.capacity}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const Spacer(),
                if (showInterestButton)
                  FilledButton.tonalIcon(
                    onPressed: onInterest,
                    icon: Icon(
                      request.isOffer
                          ? Icons.chat_bubble_outline_rounded
                          : Icons.favorite_rounded,
                      size: 18,
                    ),
                    label: Text(request.isFull
                        ? l10n.joinWaitlist
                        : request.isOffer
                            ? l10n.iAmInterested
                            : l10n.iCanHelp),
                  ),
              ],
            ),
          ],
        ),
          ),
          if (onFavoriteToggle != null)
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                tooltip: isFavorite
                    ? l10n.favoriteRemove
                    : l10n.favoriteAdd,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite
                      ? const Color(0xFFE53935)
                      : muted,
                  size: 22,
                ),
                onPressed: onFavoriteToggle,
              ),
            ),
        ],
      ),
    );
  }
}
