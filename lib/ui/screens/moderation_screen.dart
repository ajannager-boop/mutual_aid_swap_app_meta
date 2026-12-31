import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/demo/demo_store.dart';
import '../../core/metrics.dart';
import '../../core/models/request_model.dart';
import '../../core/models/warning_model.dart';
import '../../core/providers.dart';
import '../../core/repositories/moderation_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'public_profile_screen.dart';
import 'request_detail_screen.dart';

/// Moderator queue: filed reports with actions to resolve, remove
/// the listing, or ban the listing owner. Visible only to admins
/// (demo mode always, so the flow can be explored).
class ModerationScreen extends ConsumerStatefulWidget {
  const ModerationScreen({super.key});

  @override
  ConsumerState<ModerationScreen> createState() => _ModerationScreenState();
}

class _ModerationScreenState extends ConsumerState<ModerationScreen> {
  bool _openOnly = true;
  final Map<String, String> _names = {};
  final Map<String, bool> _banned = {};
  // Streams/futures created once in state, not per build.
  late final Stream<List<ReportEntry>> _reports;
  late final Future<PilotMetrics> _metrics;
  late final Future<List<CommunityPilotMetrics>> _communityMetrics;
  late final Stream<List<RequestModel>> _requests;
  final Map<String, Future<List<String>>> _nameFutures = {};
  final Map<String, Future<bool>> _bannedFutures = {};
  final Map<String, Future<List<WarningEntry>>> _warningFutures = {};
  // Bulk selection (report ids) + in-flight guard.
  final Set<String> _selected = {};
  bool _bulkBusy = false;

  @override
  void initState() {
    super.initState();
    _reports = ref.read(moderationRepositoryProvider).watchReports();
    _metrics = ref.read(moderationRepositoryProvider).loadMetrics();
    _communityMetrics =
        ref.read(moderationRepositoryProvider).loadCommunityMetrics();
    _requests = ref.read(requestRepositoryProvider).watchRequests();
  }

  Future<List<String>> _namesOf(ReportEntry report) => _nameFutures.putIfAbsent(
      report.id,
      () => Future.wait([_nameOf(report.ownerId), _nameOf(report.reporterId)]));

  Future<bool> _bannedOf(String uid) =>
      _bannedFutures.putIfAbsent(uid, () => _isBanned(uid));

  Future<List<WarningEntry>> _warningsOf(String uid) =>
      _warningFutures.putIfAbsent(
          uid, () => ref.read(moderationRepositoryProvider).warningsFor(uid));

  Future<String> _nameOf(String uid) async {
    final cached = _names[uid];
    if (cached != null) return cached;
    var name = '';
    if (!DemoStore.instance.demoMode) {
      try {
        name =
            (await ref.read(userRepositoryProvider).getUser(uid))?.name ?? '';
      } catch (_) {}
    }
    if (name.isEmpty) {
      name = switch (uid) {
        'seed-demo-2' => 'Emre K.',
        'seed-demo-5' => 'Jonas B.',
        'seed-demo-7' => 'Ayşe K.',
        'seed-demo-8' => 'Marta V.',
        'seed-demo-group' => 'Elif D.',
        _ => uid.length > 8 ? uid.substring(0, 8) : uid,
      };
    }
    _names[uid] = name;
    return name;
  }

  Future<bool> _isBanned(String uid) async {
    final cached = _banned[uid];
    if (cached != null) return cached;
    final value = await ref.read(moderationRepositoryProvider).isBanned(uid);
    _banned[uid] = value;
    return value;
  }

  String _reasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
        'spam' => l10n.reportReasonSpam,
        'inappropriate' => l10n.reportReasonInappropriate,
        'safety' => l10n.reportReasonSafety,
        'photo' => l10n.reportReasonPhoto,
        _ => l10n.reportReasonOther,
      };

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
        'reviewed' => l10n.statusReviewed,
        'dismissed' => l10n.statusDismissed,
        _ => l10n.statusOpen,
      };

  Future<bool> _confirm(String title, String body, String action) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true), child: Text(action)),
        ],
      ),
    );
    return ok == true;
  }

  /// Resolving a report removes it from the Open filter, which
  /// looked like the card vanished. Switch to All and confirm, so
  /// the moderator sees the new status and can still ban/unban.
  Future<void> _resolve(ReportEntry report, String status) async {
    final l10n = AppLocalizations.of(context)!;
    await ref
        .read(moderationRepositoryProvider)
        .setReportStatus(report.id, status);
    if (!mounted) return;
    setState(() => _openOnly = false);
    _snack(status == 'dismissed'
        ? l10n.reportDismissedSnack
        : l10n.reportReviewedSnack);
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _bulkResolve(String status) async {
    if (_selected.isEmpty || _bulkBusy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _bulkBusy = true);
    try {
      final count = await ref
          .read(moderationRepositoryProvider)
          .setReportStatuses(_selected, status);
      if (!mounted) return;
      setState(() {
        _selected.clear();
        _openOnly = false;
      });
      _snack(l10n.bulkDoneSnack(count));
    } finally {
      if (mounted) setState(() => _bulkBusy = false);
    }
  }

  void _openHistory({
    required String title,
    required String field,
    required String value,
    String? userId,
    String userName = '',
  }) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ModerationHistoryScreen(
        title: title,
        field: field,
        value: value,
        userId: userId,
        userName: userName,
        nameOf: _nameOf,
        onWarned: (uid) => setState(() => _warningFutures.remove(uid)),
      ),
    ));
  }

  /// Warn dialog: preset reason + optional note. Shared by the
  /// report card and the history screen (top-level helper below).
  Future<void> _warn(String uid, String name,
      {String reportId = '', String listingId = ''}) async {
    final sent = await showWarnDialog(context, ref,
        uid: uid, name: name, reportId: reportId, listingId: listingId);
    if (sent && mounted) {
      setState(() => _warningFutures.remove(uid));
    }
  }

  /// Pilot metrics from existing data (counts only, admin view).
  Widget _buildMetrics(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<PilotMetrics>(
      future: _metrics,
      builder: (context, snap) {
        final m = snap.data;
        if (m == null) return const SizedBox.shrink();
        String pct(double v) => '${(v * 100).round()}%';
        final stats = <(String, String)>[
          (l10n.metricsUsers, '${m.users}'),
          (l10n.metricsListings, '${m.listings}'),
          (l10n.metricsOpenListings, '${m.openListings}'),
          (l10n.metricsOffers, '${m.offers}'),
          (l10n.metricsRequests, '${m.requests}'),
          (l10n.metricsApplications, '${m.applications}'),
          (l10n.metricsMatches, '${m.matches}'),
          (l10n.metricsCompleted, '${m.completedHelps}'),
          (l10n.metricsResponseRate, pct(m.responseRate)),
          (l10n.metricsCompletionRate, pct(m.completionRate)),
        ];
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.metricsTitle,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textOf(context),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 10,
                children: [
                  for (final (label, value) in stats)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryOf(context),
                          ),
                        ),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.mutedOf(context),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              _buildCommunityMetrics(context),
              if (m.referralCounts.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  '${l10n.metricsReferrals}: '
                  '${m.referralCounts.entries.map((e) => '${e.key} ${e.value}').join(' · ')}',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: AppColors.mutedOf(context),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCommunityMetrics(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<List<CommunityPilotMetrics>>(
      future: _communityMetrics,
      builder: (context, snap) {
        final items = snap.data ?? const <CommunityPilotMetrics>[];
        if (items.isEmpty) return const SizedBox.shrink();
        String pct(double v) => '${(v * 100).round()}%';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 14),
            Text(
              l10n.communityMetricsTitle,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.textOf(context),
              ),
            ),
            const SizedBox(height: 8),
            for (final c in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textOf(context))),
                    Text(
                      '${l10n.metricsMembers} ${c.members} · '
                      '${l10n.metricsListings} ${c.listings} '
                      '(${l10n.metricsOpenListings} ${c.openListings}, '
                      '${l10n.communityOnlyBadge} ${c.communityOnlyListings}) · '
                      '${l10n.metricsCompleted} ${c.completedHelps} · '
                      '${l10n.metricsResponseRate} ${pct(c.responseRate)}',
                      style: TextStyle(
                          fontSize: 11.5,
                          height: 1.4,
                          color: AppColors.mutedOf(context)),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.moderation)),
      body: Column(
        children: [
          // Header scrolls internally when metrics/audit grow
          // (large text scale overflowed the column, squeezing
          // the report list out).
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildMetrics(context),
                  StreamBuilder<List<Map<String, dynamic>>>(
                    stream: ref
                        .read(moderationRepositoryProvider)
                        .watchAdminAudit(),
                    builder: (context, snap) {
                      final entries = snap.data ?? const [];
                      if (entries.isEmpty) return const SizedBox.shrink();
                      return ExpansionTile(
                        title: Text(
                            '${l10n.adminAuditTitle} (${entries.length})',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)),
                        children: [
                          for (final e in entries.take(20))
                            ListTile(
                              dense: true,
                              title: Text(
                                  '${e['action']} · ${e['targetType']}/${e['targetId']}',
                                  style: const TextStyle(fontSize: 12)),
                              subtitle: Text(
                                  'admin ${e['adminUid']} · report ${e['reportId']}',
                                  style: const TextStyle(fontSize: 11)),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: true, label: Text(l10n.reportsOpen)),
                ButtonSegment(value: false, label: Text(l10n.reportsAll)),
              ],
              selected: {_openOnly},
              onSelectionChanged: (s) => setState(() => _openOnly = s.first),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ReportEntry>>(
              stream: _reports,
              builder: (context, snap) {
                final all = snap.data ?? const <ReportEntry>[];
                final list = _openOnly
                    ? all.where((r) => r.status == 'open').toList()
                    : all;
                if (list.isEmpty) {
                  return Center(
                      child:
                          Text(l10n.noReports, style: TextStyle(color: muted)));
                }
                // watchReports caps at 200: say so instead of
                // silently truncating the queue.
                final cappedNote = all.length >= 200
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Text(l10n.resultsCappedNote(200),
                            style: TextStyle(fontSize: 12, color: muted)),
                      )
                    : null;
                return StreamBuilder<List<RequestModel>>(
                  stream: _requests,
                  builder: (context, reqSnap) {
                    final listings = {
                      for (final r in reqSnap.data ?? const <RequestModel>[])
                        r.id: r
                    };
                    final allSelected = list.isNotEmpty &&
                        list.every((r) => _selected.contains(r.id));
                    return Column(
                      children: [
                        if (cappedNote != null) cappedNote,
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          child: Row(
                            children: [
                              Checkbox(
                                value: allSelected,
                                onChanged: (v) => setState(() {
                                  if (v == true) {
                                    _selected.addAll(list.map((r) => r.id));
                                  } else {
                                    _selected.removeAll(list.map((r) => r.id));
                                  }
                                }),
                              ),
                              Text(l10n.selectAllReports,
                                  style: TextStyle(fontSize: 13, color: text)),
                              const Spacer(),
                              if (_selected.isNotEmpty)
                                Text(
                                    l10n.selectedReportsCount(_selected.length),
                                    style: TextStyle(
                                        fontSize: 12.5, color: muted)),
                            ],
                          ),
                        ),
                        if (_selected.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                FilledButton.tonal(
                                  onPressed: _bulkBusy
                                      ? null
                                      : () => _bulkResolve('reviewed'),
                                  child: Text(l10n.bulkMarkReviewed),
                                ),
                                OutlinedButton(
                                  onPressed: _bulkBusy
                                      ? null
                                      : () => _bulkResolve('dismissed'),
                                  child: Text(l10n.bulkDismiss),
                                ),
                                TextButton(
                                  onPressed: _bulkBusy
                                      ? null
                                      : () => setState(_selected.clear),
                                  child: Text(l10n.bulkClearSelection),
                                ),
                              ],
                            ),
                          ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: list.length,
                            itemBuilder: (ctx, i) {
                              final report = list[i];
                              final listing = listings[report.listingId];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: AppColors.borderOf(context)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Wrap: checkbox + reason/photo/
                                    // status chips + date overflowed
                                    // 320dp cards in DE.
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Checkbox(
                                          value: _selected.contains(report.id),
                                          onChanged: (v) => setState(() {
                                            if (v == true) {
                                              _selected.add(report.id);
                                            } else {
                                              _selected.remove(report.id);
                                            }
                                          }),
                                        ),
                                        Chip(
                                          label: Text(_reasonLabel(
                                              l10n, report.reason)),
                                        ),
                                        if (report.reason == 'photo' ||
                                            listing?.hasPhoto == true)
                                          Chip(
                                            avatar: const Icon(
                                                Icons.photo_outlined,
                                                size: 15),
                                            label: Text(l10n.photoReportChip),
                                          ),
                                        Chip(
                                          label: Text(_statusLabel(
                                              l10n, report.status)),
                                        ),
                                        if (report.createdAt != null)
                                          Text(
                                            DateFormat.MMMd(
                                                    Localizations.localeOf(
                                                            context)
                                                        .languageCode)
                                                .format(report.createdAt!),
                                            style: TextStyle(
                                                fontSize: 11, color: muted),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: report.listingId.isEmpty
                                          ? null
                                          : () => _openHistory(
                                                title: l10n.historyForListing,
                                                field: 'listingId',
                                                value: report.listingId,
                                              ),
                                      child: Text(
                                        listing?.title ?? report.listingId,
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: text,
                                            decoration:
                                                TextDecoration.underline),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    FutureBuilder<List<String>>(
                                      future: _namesOf(report),
                                      builder: (ctx, names) {
                                        final owner = names.data?[0] ?? '…';
                                        final reporter = names.data?[1] ?? '…';
                                        final style = TextStyle(
                                            fontSize: 12.5,
                                            color: muted,
                                            height: 1.4,
                                            decoration:
                                                TextDecoration.underline);
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            InkWell(
                                              onTap: () => _openHistory(
                                                title: l10n
                                                    .historyAboutUser(owner),
                                                field: 'ownerId',
                                                value: report.ownerId,
                                                userId: report.ownerId,
                                                userName: owner,
                                              ),
                                              child: Text(
                                                  l10n.reportOwner(owner),
                                                  style: style),
                                            ),
                                            InkWell(
                                              onTap: () => _openHistory(
                                                title: l10n
                                                    .historyByUser(reporter),
                                                field: 'reporterId',
                                                value: report.reporterId,
                                                userId: report.reporterId,
                                                userName: reporter,
                                              ),
                                              child: Text(
                                                  l10n.reportedBy(reporter),
                                                  style: style),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 6),
                                    FutureBuilder<List<WarningEntry>>(
                                      future: _warningsOf(report.ownerId),
                                      builder: (ctx, warnSnap) {
                                        final count =
                                            warnSnap.data?.length ?? 0;
                                        if (warnSnap.data == null) {
                                          return const SizedBox.shrink();
                                        }
                                        return Chip(
                                          avatar: Icon(
                                              Icons.warning_amber_rounded,
                                              size: 15,
                                              color: count > 0
                                                  ? const Color(0xFFC62828)
                                                  : muted),
                                          label:
                                              Text(l10n.warningsCount(count)),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: [
                                        if (report.listingId.isNotEmpty)
                                          OutlinedButton.icon(
                                            icon: const Icon(
                                                Icons.open_in_new_rounded,
                                                size: 16),
                                            label: Text(l10n.viewListing),
                                            onPressed: () async {
                                              // Report-based access: log
                                              // the grant first, then the
                                              // rules open this listing.
                                              final repo = ref.read(
                                                  moderationRepositoryProvider);
                                              await repo.grantAdminAccess(
                                                adminUid: currentFirebaseUid(),
                                                reportId: report.id,
                                                targetType: 'listing',
                                                targetId: report.listingId,
                                                communityId: listing
                                                        ?.communityId ??
                                                    (report.scope == 'community'
                                                        ? report.scopeId
                                                        : ''),
                                              );
                                              if (report.scope == 'community' &&
                                                  report.scopeId.isNotEmpty) {
                                                await repo.grantAdminAccess(
                                                  adminUid:
                                                      currentFirebaseUid(),
                                                  reportId: report.id,
                                                  targetType: 'community',
                                                  targetId: report.scopeId,
                                                  communityId: report.scopeId,
                                                );
                                              }
                                              final fetched = listing ??
                                                  await repo.fetchListing(
                                                      report.listingId);
                                              if (!context.mounted ||
                                                  fetched == null) {
                                                return;
                                              }
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      RequestDetailScreen(
                                                          request: fetched),
                                                ),
                                              );
                                            },
                                          ),
                                        OutlinedButton.icon(
                                          icon: const Icon(Icons.person_rounded,
                                              size: 16),
                                          label: Text(l10n.viewProfile),
                                          onPressed: () async {
                                            final name =
                                                await _nameOf(report.ownerId);
                                            if (!context.mounted) return;
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    PublicProfileScreen(
                                                  uid: report.ownerId,
                                                  fallbackName: name,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        if (report.status == 'open') ...[
                                          FilledButton.tonal(
                                            onPressed: () =>
                                                _resolve(report, 'reviewed'),
                                            child: Text(l10n.markReviewed),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                _resolve(report, 'dismissed'),
                                            child: Text(l10n.dismissReport),
                                          ),
                                        ],
                                        TextButton.icon(
                                          icon: const Icon(
                                              Icons.delete_outline_rounded,
                                              size: 16),
                                          label: Text(l10n.deleteListing),
                                          style: TextButton.styleFrom(
                                              foregroundColor:
                                                  const Color(0xFFC62828)),
                                          onPressed: () async {
                                            if (!await _confirm(
                                                l10n.deleteListing,
                                                l10n.deleteListingBody,
                                                l10n.commonDelete)) {
                                              return;
                                            }
                                            await ref
                                                .read(
                                                    moderationRepositoryProvider)
                                                .deleteListing(
                                                    report.listingId);
                                            await ref
                                                .read(
                                                    moderationRepositoryProvider)
                                                .setReportStatus(
                                                    report.id, 'reviewed');
                                            if (!mounted) return;
                                            setState(() => _openOnly = false);
                                            _snack(l10n.listingDeleted);
                                          },
                                        ),
                                        if (report.targetType == 'photo' ||
                                            report.targetType == 'message' ||
                                            report.targetType == 'rating')
                                          TextButton.icon(
                                            icon: const Icon(
                                                Icons.delete_sweep_outlined,
                                                size: 16),
                                            label: Text(
                                                l10n.deleteReportedContent),
                                            style: TextButton.styleFrom(
                                                foregroundColor:
                                                    const Color(0xFFC62828)),
                                            onPressed: () async {
                                              if (!await _confirm(
                                                  l10n.deleteReportedContent,
                                                  l10n.deleteReportedContentBody,
                                                  l10n.commonDelete)) {
                                                return;
                                              }
                                              final repo = ref.read(
                                                  moderationRepositoryProvider);
                                              switch (report.targetType) {
                                                case 'photo':
                                                  await repo.deleteListingPhoto(
                                                      report.listingId);
                                                case 'message':
                                                  await repo.deleteMessage(
                                                    scope: report.scope,
                                                    scopeId: report.scopeId,
                                                    messageId: report.targetId,
                                                  );
                                                case 'rating':
                                                  await repo.deleteRating(
                                                      report.targetId);
                                              }
                                              await repo.setReportStatus(
                                                  report.id, 'reviewed');
                                              if (!mounted) return;
                                              setState(() => _openOnly = false);
                                              _snack(
                                                  l10n.reportedContentDeleted);
                                            },
                                          ),
                                        TextButton.icon(
                                          icon: const Icon(
                                              Icons.warning_amber_rounded,
                                              size: 16),
                                          label: Text(l10n.warnUser),
                                          style: TextButton.styleFrom(
                                              foregroundColor:
                                                  const Color(0xFFEF6C00)),
                                          onPressed: () async {
                                            final name =
                                                await _nameOf(report.ownerId);
                                            await _warn(report.ownerId, name,
                                                reportId: report.id,
                                                listingId: report.listingId);
                                          },
                                        ),
                                        FutureBuilder<bool>(
                                          future: _bannedOf(report.ownerId),
                                          builder: (ctx, bannedSnap) {
                                            final banned =
                                                bannedSnap.data ?? false;
                                            return TextButton.icon(
                                              icon: Icon(
                                                  banned
                                                      ? Icons.lock_open_rounded
                                                      : Icons.block_rounded,
                                                  size: 16),
                                              label: Text(banned
                                                  ? l10n.unbanUser
                                                  : l10n.banUser),
                                              style: TextButton.styleFrom(
                                                  foregroundColor:
                                                      const Color(0xFFC62828)),
                                              onPressed: () async {
                                                final name = await _nameOf(
                                                    report.ownerId);
                                                if (!banned &&
                                                    !await _confirm(
                                                        l10n.banUser,
                                                        l10n.banUserBody(name),
                                                        l10n.banUser)) {
                                                  return;
                                                }
                                                final repo = ref.read(
                                                    moderationRepositoryProvider);
                                                if (banned) {
                                                  await repo.unbanUser(
                                                      report.ownerId);
                                                  _snack(l10n.userUnbanned);
                                                } else {
                                                  await repo.banUser(
                                                      report.ownerId, name);
                                                  _snack(l10n.userBanned);
                                                }
                                                setState(() =>
                                                    _banned[report.ownerId] =
                                                        !banned);
                                              },
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Warn dialog: preset reason (radio list) + optional note.
/// Returns true when a warning was sent. The warning record and
/// the user's admin_warning notification are written atomically
/// by ModerationRepository.warnUser.
Future<bool> showWarnDialog(
  BuildContext context,
  WidgetRef ref, {
  required String uid,
  required String name,
  String reportId = '',
  String listingId = '',
}) async {
  final l10n = AppLocalizations.of(context)!;
  var reason = kWarningReasons.first;
  final note = TextEditingController();
  final sent = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: Text(l10n.warnUserTitle(name)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.warnReasonLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              for (final code in kWarningReasons)
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  value: code,
                  groupValue: reason,
                  onChanged: (v) => setLocal(() => reason = v ?? reason),
                  title: Text(warningReasonLabel(l10n, code)),
                ),
              const SizedBox(height: 8),
              TextField(
                controller: note,
                maxLength: 500,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.warnNoteLabel,
                  hintText: l10n.warnNoteHint,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.warnSend)),
        ],
      ),
    ),
  );
  if (sent != true) return false;
  await ref.read(moderationRepositoryProvider).warnUser(
        uid: uid,
        adminId: currentFirebaseUid(),
        reason: reason,
        note: note.text,
        reportId: reportId,
        listingId: listingId,
      );
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.warnSentSnack)));
  }
  return true;
}

/// Report history for one user (as owner or reporter) or one
/// listing, plus — for a user — their warning history and a warn
/// action. Admin-only surface; warning counts never appear on
/// public profiles.
class ModerationHistoryScreen extends ConsumerStatefulWidget {
  final String title;
  final String field; // ownerId | reporterId | listingId
  final String value;
  final String? userId;
  final String userName;
  final Future<String> Function(String uid) nameOf;
  final void Function(String uid)? onWarned;

  const ModerationHistoryScreen({
    super.key,
    required this.title,
    required this.field,
    required this.value,
    this.userId,
    this.userName = '',
    required this.nameOf,
    this.onWarned,
  });

  @override
  ConsumerState<ModerationHistoryScreen> createState() =>
      _ModerationHistoryScreenState();
}

class _ModerationHistoryScreenState
    extends ConsumerState<ModerationHistoryScreen> {
  late Future<List<ReportEntry>> _history;
  Future<List<WarningEntry>>? _warnings;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final repo = ref.read(moderationRepositoryProvider);
    _history = repo.reportHistory(widget.field, widget.value);
    _warnings = widget.userId == null ? null : repo.warningsFor(widget.userId!);
  }

  String _reasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
        'spam' => l10n.reportReasonSpam,
        'inappropriate' => l10n.reportReasonInappropriate,
        'safety' => l10n.reportReasonSafety,
        'photo' => l10n.reportReasonPhoto,
        _ => l10n.reportReasonOther,
      };

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
        'reviewed' => l10n.statusReviewed,
        'dismissed' => l10n.statusDismissed,
        _ => l10n.statusOpen,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    String date(DateTime? d) => d == null
        ? ''
        : DateFormat.MMMd(Localizations.localeOf(context).languageCode)
            .format(d);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportHistoryTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.title,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: text)),
          if (widget.userId != null) ...[
            const SizedBox(height: 12),
            FutureBuilder<List<WarningEntry>>(
              future: _warnings,
              builder: (ctx, snap) {
                final warnings = snap.data ?? const <WarningEntry>[];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              size: 18, color: Color(0xFFEF6C00)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${l10n.warningsHistoryTitle} · '
                              '${l10n.warningsCount(warnings.length)}',
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: text),
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () async {
                              final sent = await showWarnDialog(context, ref,
                                  uid: widget.userId!, name: widget.userName);
                              if (sent && mounted) {
                                widget.onWarned?.call(widget.userId!);
                                setState(_load);
                              }
                            },
                            child: Text(l10n.warnUser),
                          ),
                        ],
                      ),
                      for (final w in warnings)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '${date(w.createdAt)} · '
                            '${warningReasonLabel(l10n, w.reason)}'
                            '${w.note.isEmpty ? '' : '\n“${w.note}”'}',
                            style: TextStyle(
                                fontSize: 12.5, color: muted, height: 1.4),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 16),
          FutureBuilder<List<ReportEntry>>(
            future: _history,
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return Center(
                    child: CircularProgressIndicator(
                        semanticsLabel:
                            AppLocalizations.of(context)!.commonLoading));
              }
              final list = snap.data ?? const <ReportEntry>[];
              if (list.isEmpty) {
                return Text(l10n.historyEmpty, style: TextStyle(color: muted));
              }
              return Column(
                children: [
                  for (final report in list)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.borderOf(context)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              Chip(
                                  label:
                                      Text(_reasonLabel(l10n, report.reason))),
                              Chip(
                                  label:
                                      Text(_statusLabel(l10n, report.status))),
                              if (report.createdAt != null)
                                Chip(label: Text(date(report.createdAt))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          FutureBuilder<List<String>>(
                            future: Future.wait([
                              widget.nameOf(report.ownerId),
                              widget.nameOf(report.reporterId),
                            ]),
                            builder: (ctx, names) => Text(
                              '${l10n.reportOwner(names.data?[0] ?? '…')}\n'
                              '${l10n.reportedBy(names.data?[1] ?? '…')}'
                              '${report.listingId.isEmpty ? '' : '\n${report.listingId}'}',
                              style: TextStyle(
                                  fontSize: 12.5, color: muted, height: 1.4),
                            ),
                          ),
                        ],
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
}
