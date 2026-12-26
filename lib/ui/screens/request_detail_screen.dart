import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/demo/demo_store.dart';
import '../../core/listing_discovery.dart';
import '../../core/models/user_model.dart';
import '../../core/repositories/rating_repository.dart';
import '../../core/models/request_model.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';
import '../widgets/decorative_pattern.dart';
import '../widgets/listing_photo.dart';
import '../widgets/safety_menu.dart';
import '../widgets/translatable_text.dart';
import '../widgets/map_view.dart';
import '../widgets/request_card.dart';
import 'public_profile_screen.dart';
import '../../core/providers.dart';

class RequestDetailScreen extends ConsumerWidget {
  final RequestModel request;

  const RequestDetailScreen({super.key, required this.request});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = categoryStyle(request.offerCategory);
    final daysLeft = request.expiresAt.difference(DateTime.now()).inDays;
    final l10n = AppLocalizations.of(context)!;
    final daysLabel = daysLeft < 0 ? l10n.expired : l10n.daysLeft(daysLeft + 1);
    final text = AppColors.textOf(context);
    final myUid =
        DemoStore.instance.demoMode ? DemoStore.demoUid : currentFirebaseUid();
    final translateContent =
        request.ownerId != myUid && DemoStore.instance.translateMessages;
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);

    return Scaffold(
      backgroundColor: AppColors.isDark(context)
          ? AppColors.darkBackground
          : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: style.gradient.last,
            foregroundColor: Colors.white,
            actions: [
              if (request.ownerId != myUid)
                StreamBuilder<Set<String>>(
                  stream: ref
                      .read(personalRepositoryProvider)
                      .watchFavorites(myUid),
                  builder: (context, snap) {
                    final fav = (snap.data ?? const <String>{})
                        .contains(request.id);
                    return IconButton(
                      tooltip:
                          fav ? l10n.favoriteRemove : l10n.favoriteAdd,
                      icon: Icon(fav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded),
                      color: fav ? const Color(0xFFD32F2F) : Colors.white,
                      style: IconButton.styleFrom(
                          backgroundColor: Colors.black26),
                      onPressed: () => ref
                          .read(personalRepositoryProvider)
                          .setFavorite(myUid, request.id, !fav),
                    );
                  },
                ),
              IconButton(
                tooltip: l10n.shareListing,
                icon: const Icon(Icons.share_rounded),
                color: Colors.white,
                style:
                    IconButton.styleFrom(backgroundColor: Colors.black26),
                onPressed: () => _shareListing(context),
              ),
              SafetyMenu(
                listingId: request.id,
                ownerId: request.ownerId,
                ownerName: request.ownerName,
                reporterId: DemoStore.instance.demoMode
                    ? DemoStore.demoUid
                    : (FirebaseAuth.instance.currentUser?.uid ?? ''),
                hasPhoto: request.hasPhoto,
                onBlocked: () => Navigator.of(context).pop(),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: style.gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (request.hasPhoto)
                      Positioned.fill(
                        child: ListingPhoto(
                          request: request,
                          width: double.infinity,
                          height: double.infinity,
                          borderRadius: 0,
                          fallback: const SizedBox.shrink(),
                        ),
                      ),
                    const Positioned.fill(
                      child: DecorativePattern(opacity: 0.14),
                    ),
                    if (!request.hasPhoto)
                      Hero(
                        tag: 'req-icon-${request.id}',
                        child: Container(
                          width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            width: 1.5,
                          ),
                        ),
                          child:
                              Icon(style.icon, size: 52, color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: style.color.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          localizedCategory(context, request.offerCategory),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: style.color),
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.schedule_rounded, size: 16, color: muted),
                      const SizedBox(width: 4),
                      Text(daysLabel, style: TextStyle(fontSize: 12, color: muted)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: request.isOffer
                            ? const Color(0xFFFF8F00).withOpacity(0.14)
                            : AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            request.isOffer
                                ? Icons.volunteer_activism_rounded
                                : Icons.front_hand_rounded,
                            size: 15,
                            color: request.isOffer
                                ? const Color(0xFFEF6C00)
                                : AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            request.isOffer
                                ? l10n.badgeOffer
                                : l10n.badgeRequest,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: request.isOffer
                                  ? const Color(0xFFEF6C00)
                                  : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (translateContent)
                    TranslatableText(
                      original: request.title,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: text, height: 1.25),
                      mutedColor: muted,
                    )
                  else
                    Text(
                      request.title,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: text, height: 1.25),
                    ),
                  const SizedBox(height: 12),
                  if (translateContent)
                    TranslatableText(
                      original: request.description,
                      style: TextStyle(fontSize: 15, height: 1.55, color: muted),
                      mutedColor: muted,
                    )
                  else
                    Text(
                      request.description,
                      style: TextStyle(fontSize: 15, height: 1.55, color: muted),
                    ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => PublicProfileScreen(
                                uid: request.ownerId,
                                fallbackName: request.ownerName,
                              ),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _infoRow(Icons.person_rounded, request.isOffer ? l10n.offeredBy : l10n.requestedBy, request.ownerVerified ? '${request.ownerName} · ${l10n.verifiedBadge}' : request.ownerName, text, muted),
                                ),
                                Icon(Icons.chevron_right_rounded, size: 18, color: muted),
                              ],
                            ),
                          ),
                        ),
                        StreamBuilder(
                          stream: RatingRepository.create()
                              .watchRatingsFor(request.ownerId),
                          builder: (context, snap) {
                            final list = snap.data ?? const [];
                            if (list.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            final avg =
                                list.fold<int>(0, (s, r) => s + r.stars) /
                                    list.length;
                            return Column(
                              children: [
                                Divider(
                                    height: 26,
                                    color: AppColors.borderOf(context)),
                                _infoRow(
                                  Icons.star_rounded,
                                  l10n.statRating,
                                  '${avg.toStringAsFixed(1)} / 5 (${list.length})',
                                  text,
                                  muted,
                                ),
                              ],
                            );
                          },
                        ),
                        _OwnerExtras(
                          ownerId: request.ownerId,
                          text: text,
                          muted: muted,
                          rowBuilder: _infoRow,
                        ),
                        Divider(height: 26, color: AppColors.borderOf(context)),
                        _infoRow(Icons.category_rounded, l10n.category, request.subcategory.isEmpty ? localizedCategory(context, request.offerCategory) : '${localizedCategory(context, request.offerCategory)} · ${localizedSkill(context, request.subcategory)}', text, muted),
                        if (request.isGroup) ...[
                          Divider(height: 26, color: AppColors.borderOf(context)),
                          _infoRow(
                            Icons.groups_rounded,
                            l10n.groupActivity,
                            request.eventAt == null
                                ? l10n.spotsUpTo(request.capacity)
                                : '${l10n.spotsUpTo(request.capacity)} · ${DateFormat.MMMEd(Localizations.localeOf(context).languageCode).add_Hm().format(request.eventAt!)}',
                            text,
                            muted,
                          ),
                        ],
                        if (request.locationLabel.isNotEmpty) ...[
                          Divider(height: 26, color: AppColors.borderOf(context)),
                          InkWell(
                            onTap: () => _showApproximateMap(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _infoRow(
                                      Icons.location_on_outlined,
                                      l10n.location,
                                      request.countryCode.isEmpty
                                          ? request.locationLabel
                                          : '${request.locationLabel}, ${request.countryCode}',
                                      text,
                                      muted,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.map_outlined,
                                      size: 18, color: muted),
                                ],
                              ),
                            ),
                          ),
                        ],
                        if (request.rewardNote.isNotEmpty) ...[
                          Divider(height: 26, color: AppColors.borderOf(context)),
                          if (translateContent)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.card_giftcard_rounded, size: 20, color: AppColors.primary),
                                ),
                                const SizedBox(width: 12),
                                Text(l10n.inReturn, style: TextStyle(fontSize: 13, color: muted)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TranslatableText(
                                    original: request.rewardNote,
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: text),
                                    mutedColor: muted,
                                  ),
                                ),
                              ],
                            )
                          else
                            _infoRow(Icons.card_giftcard_rounded, l10n.inReturn, request.rewardNote, text, muted),
                        ],
                        Divider(height: 26, color: AppColors.borderOf(context)),
                        _infoRow(
                          Icons.event_rounded,
                          l10n.deadline,
                          DateFormat.yMMMd(Localizations.localeOf(context).languageCode).format(request.expiresAt),
                          text,
                          muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton.icon(
                      // Pops with the listing itself so the caller can
                      // start the interest flow for the right listing
                      // even when reached via "similar listings".
                      onPressed: () => Navigator.of(context).pop(request),
                      icon: const Icon(Icons.favorite_rounded),
                      label: Text(request.isFull
                          ? l10n.joinWaitlist
                          : request.isGroup
                              ? l10n.joinGroup
                              : (request.isOffer
                                  ? l10n.iAmInterested
                                  : l10n.iCanHelp)),
                      style: FilledButton.styleFrom(
                        backgroundColor: style.color,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  _SimilarListings(current: request),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// No share_plus dependency: copy title + location + public web
  /// link to the clipboard so it can be pasted anywhere.
  Future<void> _shareListing(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    await Clipboard.setData(ClipboardData(text: listingShareText(request)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.listingLinkCopied)),
    );
  }

  void _showApproximateMap(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${request.locationLabel} · ${l10n.mapApproximateArea}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(l10n.locationPrivacyNote,
                  style: TextStyle(
                      fontSize: 12, color: AppColors.mutedOf(ctx))),
              const SizedBox(height: 12),
              SizedBox(
                height: 380,
                child: ListingMap(
                  requests: [request],
                  onTapRequest: (_) {},
                  centerLat: request.latitude ?? 0,
                  centerLng: request.longitude ?? 0,
                  centerLabel: request.locationLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value, Color text, Color muted) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 13, color: muted)),
        ),
        const SizedBox(width: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 200),
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600, color: text),
          ),
        ),
      ],
    );
  }
}
/// Member-since / completed-helps rows for the listing owner, from
/// the same public profile data the public profile screen reads.
/// Renders nothing while loading or when no profile is available;
/// in demo mode seed owners have no profile document (the demo
/// repository would return the demo user's own profile), so only
/// the demo user's own listings show these rows there.
class _OwnerExtras extends ConsumerStatefulWidget {
  final String ownerId;
  final Color text;
  final Color muted;
  final Widget Function(
      IconData icon, String label, String value, Color text, Color muted)
      rowBuilder;

  const _OwnerExtras({
    required this.ownerId,
    required this.text,
    required this.muted,
    required this.rowBuilder,
  });

  @override
  ConsumerState<_OwnerExtras> createState() => _OwnerExtrasState();
}

class _OwnerExtrasState extends ConsumerState<_OwnerExtras> {
  Future<UserModel?>? _future;

  @override
  void initState() {
    super.initState();
    final demo = DemoStore.instance.demoMode;
    if (!demo || widget.ownerId == DemoStore.demoUid) {
      _future = ref
          .read(userRepositoryProvider)
          .getUser(widget.ownerId)
          .catchError((_) => null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;
    if (future == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<UserModel?>(
      future: future,
      builder: (context, snap) {
        final user = snap.data;
        if (user == null || user.uid != widget.ownerId) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            Divider(height: 26, color: AppColors.borderOf(context)),
            widget.rowBuilder(
              Icons.calendar_month_rounded,
              l10n.memberSince(DateFormat.yMMMM(
                      Localizations.localeOf(context).languageCode)
                  .format(user.createdAt)),
              '',
              widget.text,
              widget.muted,
            ),
            if (user.helpGiven > 0) ...[
              Divider(height: 26, color: AppColors.borderOf(context)),
              widget.rowBuilder(
                Icons.volunteer_activism_rounded,
                l10n.completedHelpsLabel,
                '${user.helpGiven}',
                widget.text,
                widget.muted,
              ),
            ],
          ],
        );
      },
    );
  }
}

/// "Similar listings": same category, newest relevant first, at
/// most four. Tapping one opens its detail; an interest expressed
/// there pops back through this screen to the original caller.
class _SimilarListings extends ConsumerStatefulWidget {
  final RequestModel current;

  const _SimilarListings({required this.current});

  @override
  ConsumerState<_SimilarListings> createState() => _SimilarListingsState();
}

class _SimilarListingsState extends ConsumerState<_SimilarListings> {
  late final Stream<List<RequestModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = ref.read(requestRepositoryProvider).watchRequests();
  }

  Future<void> _openSimilar(RequestModel similar) async {
    final interested = await Navigator.of(context).push<RequestModel>(
      MaterialPageRoute(
          builder: (_) => RequestDetailScreen(request: similar)),
    );
    if (interested != null && mounted) {
      Navigator.of(context).pop(interested);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<List<RequestModel>>(
      stream: _stream,
      builder: (context, snap) {
        final similar = similarListings(
          widget.current,
          snap.data ?? const [],
          isBlockedOwner: DemoStore.instance.isBlocked,
        );
        if (similar.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            Text(
              l10n.similarListings,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textOf(context),
              ),
            ),
            const SizedBox(height: 12),
            for (final r in similar)
              RequestCard(
                request: r,
                showInterestButton: false,
                onInterest: () {},
                onTap: () => _openSimilar(r),
              ),
          ],
        );
      },
    );
  }
}
