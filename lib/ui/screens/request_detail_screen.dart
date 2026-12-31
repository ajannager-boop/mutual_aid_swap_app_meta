import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../core/demo/demo_store.dart';
import '../../core/event_ics.dart';
import '../../core/export_download.dart';
import '../../core/status.dart';
import '../../core/application_flow.dart';
import '../../core/listing_discovery.dart';
import '../../core/models/application_model.dart';
import '../../core/models/user_model.dart';
import '../../core/repositories/rating_repository.dart';
import '../../core/models/request_model.dart';
import '../../core/models/community_model.dart';
import '../../core/models/reward_model.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/centered_content.dart';
import '../widgets/category_style.dart';
import '../widgets/decorative_pattern.dart';
import '../widgets/listing_photo.dart';
import '../widgets/safety_menu.dart';
import '../widgets/translatable_text.dart';
import '../widgets/map_view.dart';
import '../widgets/request_card.dart';
import '../widgets/interest_flow.dart';
import '../widgets/live_name.dart';
import 'chat_screen.dart';
import 'group_chat_screen.dart';
import 'my_requests_screen.dart';
import 'public_profile_screen.dart';
import '../../core/providers.dart';

class RequestDetailScreen extends ConsumerStatefulWidget {
  final RequestModel request;

  const RequestDetailScreen({super.key, required this.request});

  @override
  ConsumerState<RequestDetailScreen> createState() =>
      _RequestDetailScreenState();
}

class _RequestDetailScreenState extends ConsumerState<RequestDetailScreen> {
  RequestModel get request => widget.request;
  // Streams created once, not per build.
  late final Stream<Set<String>> _favorites;
  late final Stream<List<RewardModel>> _ratings;
  // Membership gate for community-only listings (see build).
  late final Stream<CommunityModel?> _community;

  String get _myUid =>
      DemoStore.instance.demoMode ? DemoStore.demoUid : currentFirebaseUid();

  @override
  void initState() {
    super.initState();
    _favorites = ref.read(personalRepositoryProvider).watchFavorites(_myUid);
    _ratings = RatingRepository.create().watchRatingsFor(request.ownerId);
    // Only the membership gate below needs the community stream.
    // Public listings carry communityId '' and the live Firestore
    // repository throws synchronously on doc('') — watching
    // unconditionally crashed every public listing detail in
    // live mode (2026-12-27 broken-heart screen); the tolerant
    // demo repository hid it from widget tests.
    _community = (request.isCommunityOnly &&
            request.ownerId != _myUid &&
            request.communityId.isNotEmpty)
        ? ref
            .read(communityRepositoryProvider)
            .watchCommunity(request.communityId)
        : Stream<CommunityModel?>.value(null);
  }

  @override
  Widget build(BuildContext context) {
    // Community-only detail gate: the listing object can arrive
    // stale (opened before leaving/being removed, or handed in
    // from another surface), so re-verify membership live
    // instead of trusting the object. Owner always passes;
    // non-members get a locked placeholder, never the content.
    if (request.isCommunityOnly && request.ownerId != _myUid) {
      return StreamBuilder<CommunityModel?>(
        stream: _community,
        builder: (context, snap) {
          final community = snap.data;
          if (community == null &&
              snap.connectionState == ConnectionState.waiting) {
            return Scaffold(
                body: Center(
                    child: CircularProgressIndicator(
                        semanticsLabel:
                            AppLocalizations.of(context)!.commonLoading)));
          }
          if (community != null && community.isMember(_myUid)) {
            return _buildDetail(context);
          }
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 40, color: AppColors.mutedOf(context)),
                    const SizedBox(height: 12),
                    Text(l10n.communityListingsMembersOnly,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 14, color: AppColors.mutedOf(context))),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
    return _buildDetail(context);
  }

  Widget _buildDetail(BuildContext context) {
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
      body: CenteredContent(maxWidth: 820, child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            actions: [
              if (request.ownerId != myUid)
                StreamBuilder<Set<String>>(
                  stream: _favorites,
                  builder: (context, snap) {
                    final fav =
                        (snap.data ?? const <String>{}).contains(request.id);
                    return IconButton(
                      tooltip: fav ? l10n.favoriteRemove : l10n.favoriteAdd,
                      icon: Icon(fav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded),
                      color: fav ? const Color(0xFFD32F2F) : Colors.white,
                      style:
                          IconButton.styleFrom(backgroundColor: Colors.black26),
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
                style: IconButton.styleFrom(backgroundColor: Colors.black26),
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
                  // Brand banner: deep pine standard, category is
                  // only a subtle icon accent — never a light
                  // category gradient washing the whole header.
                  gradient: AppColors.heroGradient,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Brand banner only: the listing photo lives in
                    // the content as a proper image card — as a
                    // narrow header it crops meaninglessly.
                    const Positioned.fill(
                      child: DecorativePattern(opacity: 0.14),
                    ),
                    Hero(
                      tag: 'req-icon-${request.id}',
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppColors.amber.withOpacity(0.55),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(style.icon, size: 52, color: Colors.white),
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
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: style.color.withOpacity(0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            localizedCategory(context, request.offerCategory),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.isDark(context)
                                    ? Color.lerp(
                                        style.color, Colors.white, 0.45)
                                    : style.color),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.schedule_rounded, size: 16, color: muted),
                      const SizedBox(width: 4),
                      Text(daysLabel,
                          style: TextStyle(fontSize: 12, color: muted)),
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
                            ? AppColors.accent.withOpacity(0.14)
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
                                ? AppColors.accentText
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
                                  ? AppColors.accentText
                                  : AppColors.primaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (request.isEvent) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(Icons.event_rounded,
                                    color: Colors.white, size: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      DateFormat.yMMMMEEEEd(
                                              Localizations.localeOf(context)
                                                  .languageCode)
                                          .format(request.eventStartsAt!),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${DateFormat.Hm(Localizations.localeOf(context).languageCode).format(request.eventStartsAt!)} · ${request.locationLabel}',
                                      style: TextStyle(
                                          color:
                                              Colors.white.withOpacity(0.85)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () async {
                              final ics = buildEventIcs(request);
                              final ok = downloadTextFile(
                                  'elver-event.ics', ics,
                                  mime: 'text/calendar;charset=utf-8');
                              if (!ok) {
                                await Clipboard.setData(
                                    ClipboardData(text: ics));
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(l10n.addToCalendar)));
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.accentText,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.calendar_month_rounded,
                                size: 18),
                            label: Text(l10n.addToCalendar),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (translateContent)
                    TranslatableText(
                      original: request.title,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: text,
                          height: 1.25),
                      mutedColor: muted,
                    )
                  else
                    Text(
                      request.title,
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: text,
                          height: 1.25),
                    ),
                  const SizedBox(height: 12),
                  if (translateContent)
                    TranslatableText(
                      original: request.description,
                      style:
                          TextStyle(fontSize: 15, height: 1.55, color: muted),
                      mutedColor: muted,
                    )
                  else
                    Text(
                      request.description,
                      style:
                          TextStyle(fontSize: 15, height: 1.55, color: muted),
                    ),
                  if (request.hasPhoto) ...[
                    const SizedBox(height: 20),
                    ListingPhotoGallery(request: request),
                  ],
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(18)),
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
                                  child: LiveName(
                                    uid: request.ownerId,
                                    fallback: request.ownerName,
                                    builder: (ownerName) => _infoRow(
                                        Icons.person_rounded,
                                        request.isOffer
                                            ? l10n.offeredBy
                                            : l10n.requestedBy,
                                        (request.ownerVerified &&
                                                !DemoStore.instance.demoMode)
                                            ? '$ownerName · ${l10n.verifiedBadge}'
                                            : ownerName,
                                        text,
                                        muted),
                                  ),
                                ),
                                Icon(Icons.chevron_right_rounded,
                                    size: 18, color: muted),
                              ],
                            ),
                          ),
                        ),
                        StreamBuilder(
                          stream: _ratings,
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
                        _infoRow(
                            Icons.category_rounded,
                            l10n.category,
                            request.subcategory.isEmpty
                                ? localizedCategory(
                                    context, request.offerCategory)
                                : '${localizedCategory(context, request.offerCategory)} · ${localizedSkill(context, request.subcategory)}',
                            text,
                            muted),
                        if (request.isGroup) ...[
                          Divider(
                              height: 26, color: AppColors.borderOf(context)),
                          _infoRow(
                            Icons.groups_rounded,
                            l10n.groupActivity,
                            request.isUnlimited
                                ? l10n.unlimitedBadge
                                : l10n.spotsUpTo(request.capacity),
                            text,
                            muted,
                          ),
                        ] else if (request.capacity > 1) ...[
                          Divider(
                              height: 26, color: AppColors.borderOf(context)),
                          _infoRow(
                            Icons.people_outline_rounded,
                            l10n.participantsOf(
                                request.acceptedCount, request.capacity),
                            l10n.spotsUpTo(request.capacity),
                            text,
                            muted,
                          ),
                        ],
                        if (request.isUnlimited && !request.isGroup) ...[
                          Divider(
                              height: 26, color: AppColors.borderOf(context)),
                          _infoRow(
                            Icons.all_inclusive_rounded,
                            l10n.capacityUnlimited,
                            l10n.unlimitedBadge,
                            text,
                            muted,
                          ),
                        ],
                        if (request.locationLabel.isNotEmpty) ...[
                          Divider(
                              height: 26, color: AppColors.borderOf(context)),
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
                          Divider(
                              height: 26, color: AppColors.borderOf(context)),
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
                                  child: Icon(Icons.card_giftcard_rounded,
                                      size: 20,
                                      color: AppColors.primaryOf(context)),
                                ),
                                const SizedBox(width: 12),
                                Text(l10n.inReturn,
                                    style:
                                        TextStyle(fontSize: 13, color: muted)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TranslatableText(
                                    original: request.rewardNote,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: text),
                                    mutedColor: muted,
                                  ),
                                ),
                              ],
                            )
                          else
                            _infoRow(Icons.card_giftcard_rounded, l10n.inReturn,
                                request.rewardNote, text, muted),
                        ],
                        Divider(height: 26, color: AppColors.borderOf(context)),
                        _infoRow(
                          Icons.event_rounded,
                          l10n.deadline,
                          DateFormat.yMMMd(
                                  Localizations.localeOf(context).languageCode)
                              .format(request.expiresAt),
                          text,
                          muted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _DetailCta(request: request, myUid: myUid, style: style),
                  _SimilarListings(current: request),
                ],
              ),
            ),
          ),
        ],
      )),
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
                  style:
                      TextStyle(fontSize: 12, color: AppColors.mutedOf(ctx))),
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

  Widget _infoRow(
      IconData icon, String label, String value, Color text, Color muted) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: AppColors.primaryOf(context)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: TextStyle(fontSize: 13, color: muted)),
        ),
        const SizedBox(width: 12),
        // Flexible, not a fixed 200px box: label + value + icon
        // overflowed narrow screens (27-64px in widget tests),
        // which in debug paints the row as an error.
        Flexible(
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
              l10n.memberSince(
                  DateFormat.yMMMM(Localizations.localeOf(context).languageCode)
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
  late final Stream<List<ApplicationModel>> _apps;

  @override
  void initState() {
    super.initState();
    _stream = ref.read(requestRepositoryProvider).watchRequests();
    final uid =
        DemoStore.instance.demoMode ? DemoStore.demoUid : currentFirebaseUid();
    _apps = ref.read(applicationRepositoryProvider).watchApplications(uid);
  }

  Future<void> _openSimilar(RequestModel similar) async {
    final interested = await Navigator.of(context).push<RequestModel>(
      MaterialPageRoute(builder: (_) => RequestDetailScreen(request: similar)),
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
        return StreamBuilder<List<ApplicationModel>>(
          stream: _apps,
          builder: (context, appSnap) {
            final myUid = DemoStore.instance.demoMode
                ? DemoStore.demoUid
                : currentFirebaseUid();
            final statusByListing = {
              for (final a in appSnap.data ?? const <ApplicationModel>[])
                if (a.applicantId == myUid) a.requestId: a.status,
            };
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
                    isOwn: r.ownerId == myUid,
                    myStatus: statusByListing[r.id],
                    showInterestButton: false,
                    onInterest: () {},
                    onTap: () => _openSimilar(r),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// Detail call-to-action with the viewer's own application state:
/// pending/chatting/active/waitlisted/completed/ended are shown
/// explicitly (with withdraw and open-chat actions) instead of
/// repeating the generic interest button, which previously just
/// answered "saved" on a repeat tap.
class _DetailCta extends ConsumerStatefulWidget {
  final RequestModel request;
  final String myUid;
  final CategoryStyle style;
  const _DetailCta(
      {required this.request, required this.myUid, required this.style});

  @override
  ConsumerState<_DetailCta> createState() => _DetailCtaState();
}

class _DetailCtaState extends ConsumerState<_DetailCta> {
  RequestModel get request => widget.request;
  String get myUid => widget.myUid;
  CategoryStyle get style => widget.style;
  late final Stream<List<ApplicationModel>> _applications;

  @override
  void initState() {
    super.initState();
    _applications =
        ref.read(applicationRepositoryProvider).watchApplications(myUid);
  }

  Future<void> _withdraw(
      BuildContext context, WidgetRef ref, ApplicationModel app) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.withdrawConfirmTitle),
        content: Text(l10n.withdrawConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.withdrawInterest)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref
          .read(applicationRepositoryProvider)
          .setStatus(app.id, ApplicationStatus.withdrawn);
      await ref.read(notificationRepositoryProvider).notify(
            recipientId: request.ownerId,
            type: NotificationType.applicantWithdrawn,
            actorId: myUid,
            actorName: '',
            listingId: request.id,
            listingTitle: request.title,
            applicationId: app.id,
          );
      await ref
          .read(notificationRepositoryProvider)
          .removeNotification(request.ownerId, 'interest_${request.id}_$myUid');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.withdrawnSnack)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.actionFailedRetry)));
    }
  }

  void _openChat(BuildContext context, ApplicationModel app) {
    if (request.isGroup &&
        app.status != ApplicationStatus.chatting &&
        app.status != ApplicationStatus.waitlisted) {
      Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => GroupChatScreen(request: request)));
    } else {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ChatScreen(request: request, application: app)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (request.ownerId == myUid) {
      return SizedBox(
        width: double.infinity,
        height: 54,
        child: FilledButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => MyRequestsScreen(focusListingId: request.id),
          )),
          icon: const Icon(Icons.list_alt_rounded),
          label: Text(l10n.ownListingManage),
          style: FilledButton.styleFrom(
            backgroundColor: style.color,
            foregroundColor: Colors.white,
          ),
        ),
      );
    }
    return StreamBuilder<List<ApplicationModel>>(
      stream: _applications,
      builder: (context, snap) {
        final apps = snap.data ?? const <ApplicationModel>[];
        ApplicationModel? mine;
        for (final a in apps) {
          if (a.requestId == request.id && a.applicantId == myUid) {
            mine = a;
          }
        }
        final closed = !request.isOpen || request.isExpired;
        final status = mine?.status;
        final live = status != null &&
            [
              ApplicationStatus.pending,
              ApplicationStatus.chatting,
              ApplicationStatus.active,
              ApplicationStatus.waitlisted,
              'completed'
            ].contains(status);
        final statusText = switch (status) {
          ApplicationStatus.pending => l10n.ownStatusPending,
          ApplicationStatus.chatting => l10n.ownStatusChatting,
          ApplicationStatus.active => l10n.ownStatusActive,
          ApplicationStatus.waitlisted => l10n.ownStatusWaitlisted,
          'completed' => l10n.ownStatusCompleted,
          _ => (mine == null ? null : l10n.ownStatusEnded),
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (statusText != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary
                      .withOpacity(AppColors.isDark(context) ? 0.20 : 0.10),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: AppColors.primary.withOpacity(0.35)),
                ),
                child: Row(
                  children: [
                    Icon(
                      live
                          ? Icons.hourglass_top_rounded
                          : Icons.info_outline_rounded,
                      color: AppColors.primaryOf(context),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        statusText,
                        style: TextStyle(
                            fontSize: 13.5,
                            height: 1.4,
                            color: AppColors.textOf(context)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              height: 54,
              child: live
                  ? FilledButton.icon(
                      onPressed: status == ApplicationStatus.pending
                          ? null
                          : () => _openChat(context, mine!),
                      icon: const Icon(Icons.chat_bubble_rounded),
                      label: Text(status == ApplicationStatus.pending
                          ? l10n.waitingForAcceptance
                          : l10n.chat),
                      style: FilledButton.styleFrom(
                        backgroundColor: style.color,
                        foregroundColor: Colors.white,
                      ),
                    )
                  : FilledButton.icon(
                      onPressed: closed
                          ? null
                          : () async {
                              final me = await ref
                                  .read(userRepositoryProvider)
                                  .getUser(myUid);
                              if (!context.mounted) return;
                              await showInterestFlow(context, ref, request,
                                  uid: myUid,
                                  actorName: (me?.name.isNotEmpty ?? false)
                                      ? me!.name
                                      : (currentFirebaseUser()?.displayName ??
                                          ''));
                            },
                      icon: const Icon(Icons.favorite_rounded),
                      label: Text(closed
                          ? l10n.statusClosed
                          : request.isFull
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
            if (mine != null && canWithdraw(mine.status))
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _withdraw(context, ref, mine!),
                  icon: const Icon(Icons.undo_rounded, size: 16),
                  label: Text(mine.status == ApplicationStatus.active
                      ? l10n.giveUpSpot
                      : l10n.withdrawInterest),
                ),
              ),
          ],
        );
      },
    );
  }
}
