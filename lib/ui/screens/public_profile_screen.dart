import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/demo/demo_store.dart';
import '../../core/models/request_model.dart';
import '../../core/models/reward_model.dart';
import '../../core/models/user_model.dart';
import '../../core/providers.dart';
import '../../core/taxonomy.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';
import '../widgets/safety_menu.dart';
import 'moderation_screen.dart' show showWarnDialog;
import 'request_detail_screen.dart';

const _languageNames = {
  'en': 'English',
  'tr': 'Türkçe',
  'nl': 'Nederlands',
  'de': 'Deutsch',
};

/// Public profile: who this person is, what they can offer, how
/// others rated them. Approximate city only — never exact location,
/// email or phone (those stay private / shared in chat by choice).
class PublicProfileScreen extends ConsumerStatefulWidget {
  final String uid;
  final String fallbackName;

  const PublicProfileScreen({
    super.key,
    required this.uid,
    this.fallbackName = '',
  });

  @override
  ConsumerState<PublicProfileScreen> createState() =>
      _PublicProfileScreenState();
}

class _PublicProfileScreenState extends ConsumerState<PublicProfileScreen> {
  UserModel? _user;
  bool _loading = true;
  // Streams created once, not per build (each build previously
  // resubscribed Firestore listeners). Broadcast because the
  // ratings stream feeds two StreamBuilders.
  late final Future<bool> _adminFuture;
  Future<int>? _warningCount;
  late final Stream<List<RewardModel>> _ratings;
  late final Stream<List<RequestModel>> _requests;

  @override
  void initState() {
    super.initState();
    _adminFuture =
        ref.read(moderationRepositoryProvider).isAdmin(currentFirebaseUid());
    _ratings = ref
        .read(ratingRepositoryProvider)
        .watchRatingsFor(widget.uid)
        .asBroadcastStream();
    _requests = ref.read(requestRepositoryProvider).watchRequests();
    _load();
  }

  Future<void> _load() async {
    UserModel? user;
    if (DemoStore.instance.demoMode && widget.uid == DemoStore.demoUid) {
      user = DemoStore.instance.demoUser();
    } else {
      try {
        user = await ref.read(userRepositoryProvider).getUser(widget.uid);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _user = user ?? UserModel(uid: widget.uid, name: widget.fallbackName);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    final user = _user;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.viewProfile)),
      body: _loading || user == null
          ? Center(
              child: CircularProgressIndicator(
                  semanticsLabel: AppLocalizations.of(context)!.commonLoading))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [
                          AppColors.primary,
                          AppColors.primaryLight
                        ]),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        user.name.isNotEmpty
                            ? user.name.substring(0, 1).toUpperCase()
                            : '?',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(user.name,
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: text)),
                              ),
                              if (user.emailVerified &&
                                  !DemoStore.instance.demoMode) ...[
                                const SizedBox(width: 6),
                                Icon(Icons.verified_rounded,
                                    size: 18,
                                    color: AppColors.primaryOf(context)),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (user.city.isNotEmpty)
                                user.countryCode.isEmpty
                                    ? user.city
                                    : '${user.city}, ${user.countryCode}',
                              l10n.memberSince(DateFormat.yMMMM(
                                      Localizations.localeOf(context)
                                          .languageCode)
                                  .format(user.createdAt)),
                            ].join(' · '),
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (user.bio.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(user.bio,
                      style: TextStyle(fontSize: 15, height: 1.5, color: text)),
                ],
                const SizedBox(height: 18),
                StreamBuilder<List<RewardModel>>(
                  stream: _ratings,
                  builder: (context, snap) {
                    final ratings = snap.data ?? const <RewardModel>[];
                    final avg = ratings.isEmpty
                        ? 0.0
                        : ratings.fold<int>(0, (s, r) => s + r.stars) /
                            ratings.length;
                    return Row(
                      children: [
                        _stat(
                            surface,
                            text,
                            muted,
                            Icons.star_rounded,
                            ratings.isEmpty ? '—' : avg.toStringAsFixed(1),
                            l10n.statRating),
                        const SizedBox(width: 10),
                        _stat(
                            surface,
                            text,
                            muted,
                            Icons.volunteer_activism_rounded,
                            '${user.helpGiven}',
                            l10n.completedHelpsLabel),
                        const SizedBox(width: 10),
                        _stat(surface, text, muted, Icons.rate_review_rounded,
                            '${ratings.length}', l10n.reviewsLabel),
                      ],
                    );
                  },
                ),
                // Admin-only: warning count + warn action. Never
                // shown to regular users (rules also block reads).
                FutureBuilder<bool>(
                  future: _adminFuture,
                  builder: (context, adminSnap) {
                    if (adminSnap.data != true) {
                      return const SizedBox.shrink();
                    }
                    _warningCount ??= ref
                        .read(moderationRepositoryProvider)
                        .warningsFor(widget.uid)
                        .then((w) => w.length);
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              size: 18, color: Color(0xFFEF6C00)),
                          const SizedBox(width: 8),
                          FutureBuilder<int>(
                            future: _warningCount,
                            builder: (context, countSnap) => Text(
                              l10n.warningsCount(countSnap.data ?? 0),
                              style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: text),
                            ),
                          ),
                          const Spacer(),
                          FilledButton.tonal(
                            onPressed: () async {
                              final sent = await showWarnDialog(context, ref,
                                  uid: widget.uid, name: user.name);
                              if (sent && mounted) {
                                setState(() => _warningCount = null);
                              }
                            },
                            child: Text(l10n.warnUser),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                if (user.languages.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _sectionTitle(l10n.languagesLabel, text),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final lang in user.languages)
                        Chip(
                          avatar: const Icon(Icons.language_rounded, size: 16),
                          label: Text(_languageNames[lang] ?? lang),
                        ),
                    ],
                  ),
                ],
                if (user.skills.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _sectionTitle(l10n.skillsLabel, text),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final skill in user.skills)
                        Chip(
                          avatar: Icon(
                            categoryStyle(kSkillCategory[skill] ?? skill).icon,
                            size: 16,
                            color: categoryStyle(kSkillCategory[skill] ?? skill)
                                .color,
                          ),
                          label: Text(localizedSkill(context, skill)),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 24),
                _sectionTitle(l10n.activeListingsLabel, text),
                const SizedBox(height: 8),
                StreamBuilder<List<RequestModel>>(
                  stream: _requests,
                  builder: (context, snap) {
                    final mine = (snap.data ?? const <RequestModel>[])
                        .where((r) =>
                            r.ownerId == user.uid && r.isOpen && !r.isExpired)
                        .toList();
                    if (mine.isEmpty) {
                      return Text(l10n.noActiveListings,
                          style: TextStyle(color: muted));
                    }
                    return Column(
                      children: [
                        for (final r in mine)
                          Card(
                            color: surface,
                            child: ListTile(
                              leading: Icon(categoryStyle(r.offerCategory).icon,
                                  color: categoryStyle(r.offerCategory).color),
                              title: Text(r.title,
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(r.subcategory.isEmpty
                                  ? localizedCategory(context, r.offerCategory)
                                  : localizedSkill(context, r.subcategory)),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      RequestDetailScreen(request: r),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                _sectionTitle(l10n.reviewsLabel, text),
                const SizedBox(height: 8),
                StreamBuilder<List<RewardModel>>(
                  stream: _ratings,
                  builder: (context, snap) {
                    final ratings = [...(snap.data ?? const <RewardModel>[])]
                      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
                    if (ratings.isEmpty) {
                      return Text(l10n.noReviewsYet,
                          style: TextStyle(color: muted));
                    }
                    return Column(
                      children: [
                        for (final r in ratings)
                          Card(
                            color: surface,
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      for (var i = 0; i < 5; i++)
                                        Icon(
                                          i < r.stars
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 16,
                                          color: const Color(0xFFFFB300),
                                        ),
                                      const Spacer(),
                                      Text(
                                        DateFormat.yMMMd(
                                                Localizations.localeOf(context)
                                                    .languageCode)
                                            .format(r.createdAt),
                                        style: TextStyle(
                                            fontSize: 12, color: muted),
                                      ),
                                      if (r.fromUid.isNotEmpty &&
                                          r.fromUid !=
                                              (DemoStore.instance.demoMode
                                                  ? DemoStore.demoUid
                                                  : currentFirebaseUid()))
                                        IconButton(
                                          tooltip: l10n.report,
                                          icon: const Icon(Icons.flag_outlined,
                                              size: 17),
                                          onPressed: () => showReportDialog(
                                            context,
                                            listingId: r.requestId,
                                            ownerId: r.fromUid,
                                            reporterId:
                                                DemoStore.instance.demoMode
                                                    ? DemoStore.demoUid
                                                    : currentFirebaseUid(),
                                            targetType: 'rating',
                                            targetId: r.id,
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (r.comment.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(r.comment,
                                        style: TextStyle(
                                            fontSize: 14, color: text)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _sectionTitle(String title, Color text) => Text(title,
      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text));

  Widget _stat(Color surface, Color text, Color muted, IconData icon,
      String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w800, color: text)),
            Text(label,
                style: TextStyle(fontSize: 11, color: muted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
