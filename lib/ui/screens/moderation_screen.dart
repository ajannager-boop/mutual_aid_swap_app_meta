import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/demo/demo_store.dart';
import '../../core/models/request_model.dart';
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

  Future<String> _nameOf(String uid) async {
    final cached = _names[uid];
    if (cached != null) return cached;
    var name = '';
    if (!DemoStore.instance.demoMode) {
      try {
        name = (await ref.read(userRepositoryProvider).getUser(uid))?.name ?? '';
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
              stream: ref.read(moderationRepositoryProvider).watchReports(),
              builder: (context, snap) {
                final all = snap.data ?? const <ReportEntry>[];
                final list = _openOnly
                    ? all.where((r) => r.status == 'open').toList()
                    : all;
                if (list.isEmpty) {
                  return Center(
                      child: Text(l10n.noReports,
                          style: TextStyle(color: muted)));
                }
                return StreamBuilder<List<RequestModel>>(
                  stream: ref.read(requestRepositoryProvider).watchRequests(),
                  builder: (context, reqSnap) {
                    final listings = {
                      for (final r in reqSnap.data ?? const <RequestModel>[])
                        r.id: r
                    };
                    return ListView.builder(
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
                              Row(
                                children: [
                                  Chip(
                                    label: Text(
                                        _reasonLabel(l10n, report.reason)),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const SizedBox(width: 8),
                                  if (report.reason == 'photo' ||
                                      listing?.hasPhoto == true)
                                    Chip(
                                      avatar: const Icon(
                                          Icons.photo_outlined,
                                          size: 15),
                                      label: Text(l10n.photoReportChip),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    label: Text(
                                        _statusLabel(l10n, report.status)),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const Spacer(),
                                  if (report.createdAt != null)
                                    Text(
                                      DateFormat.MMMd(Localizations.localeOf(
                                                  context)
                                              .languageCode)
                                          .format(report.createdAt!),
                                      style: TextStyle(
                                          fontSize: 11, color: muted),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                listing?.title ?? report.listingId,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: text),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              FutureBuilder<List<String>>(
                                future: Future.wait([
                                  _nameOf(report.ownerId),
                                  _nameOf(report.reporterId),
                                ]),
                                builder: (ctx, names) {
                                  final owner = names.data?[0] ?? '…';
                                  final reporter = names.data?[1] ?? '…';
                                  return Text(
                                    '${l10n.reportOwner(owner)}\n${l10n.reportedBy(reporter)}',
                                    style: TextStyle(
                                        fontSize: 12.5,
                                        color: muted,
                                        height: 1.4),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  if (listing != null)
                                    OutlinedButton.icon(
                                      icon: const Icon(
                                          Icons.open_in_new_rounded,
                                          size: 16),
                                      label: Text(l10n.viewListing),
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => RequestDetailScreen(
                                              request: listing),
                                        ),
                                      ),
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
                                          builder: (_) => PublicProfileScreen(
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
                                          .read(moderationRepositoryProvider)
                                          .deleteListing(report.listingId);
                                      await ref
                                          .read(moderationRepositoryProvider)
                                          .setReportStatus(
                                              report.id, 'reviewed');
                                      if (!mounted) return;
                                      setState(() => _openOnly = false);
                                      _snack(l10n.listingDeleted);
                                    },
                                  ),
                                  FutureBuilder<bool>(
                                    future: _isBanned(report.ownerId),
                                    builder: (ctx, bannedSnap) {
                                      final banned = bannedSnap.data ?? false;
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
                                          final name =
                                              await _nameOf(report.ownerId);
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
                                            await repo
                                                .unbanUser(report.ownerId);
                                            _snack(l10n.userUnbanned);
                                          } else {
                                            await repo.banUser(
                                                report.ownerId, name);
                                            _snack(l10n.userBanned);
                                          }
                                          setState(() =>
                                              _banned[report.ownerId] = !banned);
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
