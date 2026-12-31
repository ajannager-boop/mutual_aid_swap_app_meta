import 'package:flutter/material.dart';
import 'listing_photo.dart';
import '../../core/demo/demo_store.dart';
import '../../core/application_flow.dart';
import '../../core/models/request_model.dart';
import '../../core/status.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'category_style.dart';
import 'live_name.dart';
import 'translatable_text.dart';

class RequestCard extends StatelessWidget {
  final RequestModel request;
  final VoidCallback onInterest;
  final VoidCallback? onTap;
  final bool showInterestButton;
  final String? matchLabel;
  final String? distanceLabel;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  /// Marks the viewer's own listing in the feed.
  final bool isOwn;

  /// Viewer's own application status for this listing, if any.
  /// Live statuses (pending/chatting/active/waitlisted/completed)
  /// replace the interest CTA with a status label so the card
  /// never invites a duplicate interest; ended statuses
  /// (withdrawn/rejected/...) keep the CTA for re-interest.
  final String? myStatus;

  /// Tap action for the status label (open chat / detail).
  /// Null renders the status label disabled.
  final VoidCallback? onStatusTap;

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
    this.isOwn = false,
    this.myStatus,
    this.onStatusTap,
  });

  Widget _chip(
      BuildContext context, IconData? icon, String label, Color color) {
    // Chip text must stay AA in both themes: category colours are
    // tuned for light surfaces, so lighten them on dark ones.
    final fg = AppColors.isDark(context)
        ? Color.lerp(color, Colors.white, 0.45)!
        : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(AppColors.isDark(context) ? 0.22 : 0.11),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
        ),
      ]),
    );
  }

  bool get _liveStatus => myStatus != null && !canReapply(myStatus!);

  IconData get _statusIcon => switch (myStatus) {
        ApplicationStatus.pending => Icons.hourglass_top_rounded,
        ApplicationStatus.waitlisted => Icons.hourglass_bottom_rounded,
        ApplicationStatus.completed => Icons.check_circle_rounded,
        _ => Icons.chat_bubble_rounded,
      };

  String _statusLabel(AppLocalizations l10n) => switch (myStatus) {
        ApplicationStatus.pending => l10n.waitingForAcceptance,
        ApplicationStatus.waitlisted => l10n.waitlisted,
        ApplicationStatus.chatting => l10n.chat,
        ApplicationStatus.active => l10n.chat,
        ApplicationStatus.completed => l10n.completed,
        _ => l10n.waitingForAcceptance,
      };

  @override
  Widget build(BuildContext context) {
    final style = categoryStyle(request.offerCategory);
    final daysLeft = request.expiresAt.difference(DateTime.now()).inDays;
    final l10n = AppLocalizations.of(context)!;
    final daysLabel = daysLeft < 0 ? l10n.expired : l10n.daysLeft(daysLeft + 1);
    final surface = AppColors.surfaceOf(context);
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final titleStyle = TextStyle(
        fontSize: 16.5, fontWeight: FontWeight.w800, height: 1.25, color: text);
    final descStyle = TextStyle(fontSize: 13.5, color: muted, height: 1.4);

    // Light sage/peach pills glare on dark cards; use deep tints
    // with light foregrounds there (both AA on the tint).
    final dark = AppColors.isDark(context);
    final badgeFg = request.isOffer
        ? (dark ? AppColors.primaryLight : AppColors.primary)
        : (dark ? const Color(0xFFFFB74D) : AppColors.accentDeep);
    final badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: request.isOffer
            ? (dark ? AppColors.primary.withOpacity(0.35) : AppColors.sage)
            : (dark ? AppColors.accent.withOpacity(0.22) : AppColors.peach),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          request.isOffer
              ? Icons.volunteer_activism_rounded
              : Icons.front_hand_rounded,
          size: 13,
          color: badgeFg,
        ),
        const SizedBox(width: 5),
        Text(request.isOffer ? l10n.badgeOffer : l10n.badgeRequest,
            style: TextStyle(
                fontSize: 11.5, fontWeight: FontWeight.w800, color: badgeFg)),
      ]),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderOf(context)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark
                      .withOpacity(AppColors.isDark(context) ? 0.3 : 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            // Stack, not Row+IntrinsicHeight (the CTA LayoutBuilder
            // has no intrinsic size): the photo column is pinned
            // top-to-bottom so it stretches to the content height
            // (a fixed 176 left an empty strip under taller cards).
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 132,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'req-icon-${request.id}',
                        child: ListingPhoto(
                          request: request,
                          width: 132,
                          height: double.infinity,
                          borderRadius: 0,
                          fallback: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: style.gradient,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child:
                                Icon(style.icon, color: Colors.white, size: 44),
                          ),
                        ),
                      ),
                      Positioned(left: 8, top: 8, child: badge),
                      if (onFavoriteToggle != null)
                        // Bottom-right: top-right overlapped the
                        // Request/Offer badge on the 132-wide photo.
                        Positioned(
                          right: 6,
                          bottom: 6,
                          child: Material(
                            color: Colors.white.withOpacity(0.94),
                            shape: const CircleBorder(),
                            child: IconButton(
                              constraints: const BoxConstraints(
                                  minWidth: 40, minHeight: 40),
                              padding: EdgeInsets.zero,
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
                                size: 20,
                              ),
                              onPressed: onFavoriteToggle,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 132),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (DemoStore.instance.translateMessages)
                          TranslatableText(
                            original: request.title,
                            style: titleStyle,
                            mutedColor: muted,
                            maxLines: 2,
                            showLoading: false,
                          )
                        else
                          Text(request.title,
                              style: titleStyle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        if (DemoStore.instance.translateMessages)
                          TranslatableText(
                            original: request.description,
                            style: descStyle,
                            mutedColor: muted,
                            maxLines: 2,
                            showLoading: false,
                          )
                        else
                          Text(request.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: descStyle),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.person_outline_rounded,
                                  size: 14, color: muted),
                              const SizedBox(width: 4),
                              Flexible(
                                child: LiveNameText(
                                    uid: request.ownerId,
                                    fallback: request.ownerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        TextStyle(fontSize: 12, color: muted)),
                              ),
                              if (request.ownerVerified &&
                                  !DemoStore.instance.demoMode) ...[
                                const SizedBox(width: 3),
                                Tooltip(
                                  message: l10n.verifiedBadge,
                                  child: Icon(Icons.verified_rounded,
                                      size: 14,
                                      color: AppColors.primaryOf(context)),
                                ),
                              ],
                            ]),
                            if (distanceLabel != null)
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.near_me_outlined,
                                    size: 14, color: muted),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(distanceLabel!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 12, color: muted)),
                                ),
                              ]),
                            if (request.locationLabel.isNotEmpty)
                              Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.location_on_outlined,
                                    size: 14, color: muted),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    request.countryCode.isEmpty
                                        ? request.locationLabel
                                        : '${request.locationLabel}, ${request.countryCode}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        TextStyle(fontSize: 12, color: muted),
                                  ),
                                ),
                              ]),
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.schedule_rounded,
                                  size: 14, color: muted),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(daysLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        TextStyle(fontSize: 12, color: muted)),
                              ),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(builder: (context, constraints) {
                          final chips =
                              Wrap(spacing: 6, runSpacing: 6, children: [
                            _chip(
                              context,
                              null,
                              request.subcategory.isEmpty
                                  ? localizedCategory(
                                      context, request.offerCategory)
                                  : localizedSkill(
                                      context, request.subcategory),
                              style.color,
                            ),
                            if (request.isGroup)
                              _chip(
                                context,
                                Icons.groups_rounded,
                                request.isFull
                                    ? l10n.fullBadge
                                    : request.capacityCountLabel,
                                AppColors.primary,
                              )
                            else if (request.capacity > 1)
                              _chip(
                                context,
                                Icons.people_outline_rounded,
                                request.isFull
                                    ? l10n.fullBadge
                                    : request.capacityCountLabel,
                                AppColors.primary,
                              ),
                            if (request.isUnlimited && !request.isGroup)
                              _chip(
                                context,
                                Icons.all_inclusive_rounded,
                                l10n.unlimitedBadge,
                                AppColors.primary,
                              ),
                            if (request.communityName.isNotEmpty)
                              _chip(context, Icons.groups_outlined,
                                  request.communityName, AppColors.primary),
                            if (request.isCommunityOnly)
                              _chip(context, Icons.lock_rounded,
                                  l10n.communityOnlyBadge, AppColors.primary),
                            if (isOwn)
                              _chip(context, Icons.person_rounded,
                                  l10n.yourListing, AppColors.primary),
                            if (!showInterestButton && _liveStatus)
                              _chip(context, _statusIcon, _statusLabel(l10n),
                                  AppColors.primary),
                            if (matchLabel != null)
                              _chip(context, Icons.auto_awesome_rounded,
                                  matchLabel!, AppColors.primary),
                          ]);
                          if (!showInterestButton) return chips;
                          final button = FilledButton.tonalIcon(
                            onPressed: _liveStatus ? onStatusTap : onInterest,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill)),
                            ),
                            icon: Icon(
                              _liveStatus
                                  ? _statusIcon
                                  : request.isOffer
                                      ? Icons.chat_bubble_outline_rounded
                                      : Icons.favorite_rounded,
                              size: 17,
                            ),
                            label: Text(_liveStatus
                                ? _statusLabel(l10n)
                                : request.isFull
                                    ? l10n.joinWaitlist
                                    : request.isOffer
                                        ? l10n.iAmInterested
                                        : l10n.iCanHelp),
                          );
                          // Narrow card / large text: stack instead of squeezing
                          // the chips into a sliver next to the CTA.
                          if (constraints.maxWidth < 340) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                chips,
                                const SizedBox(height: 10),
                                Align(
                                    alignment: Alignment.centerRight,
                                    child: button),
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(child: chips),
                              const SizedBox(width: 8),
                              button,
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
