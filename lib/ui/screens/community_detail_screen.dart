import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/invite.dart';

import '../../core/expiry_sweep.dart';
import '../../core/models/community_model.dart';
import '../../core/pagination.dart';
import '../../core/models/application_model.dart';
import '../../core/models/request_model.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/empty_state.dart';
import '../widgets/interest_flow.dart';
import '../widgets/request_card.dart';
import '../widgets/community_unread_badge.dart';
import '../widgets/translatable_text.dart';
import '../widgets/live_name.dart';
import 'communities_screen.dart';
import 'community_chat_screen.dart';
import 'invite_screen.dart';
import 'request_detail_screen.dart';

/// Community detail: header + join/leave, owner/moderator
/// announcements (members read), the community's listing feed, and
/// the member list (owner manages moderators / removes members).
class CommunityDetailScreen extends ConsumerStatefulWidget {
  final String communityId;

  /// Invite code from a deep link (?community=&code=): when set
  /// and the user is not a member yet, joining is attempted once
  /// automatically (valid code = immediate membership).
  final String inviteCode;
  const CommunityDetailScreen(
      {super.key, required this.communityId, this.inviteCode = ''});

  @override
  ConsumerState<CommunityDetailScreen> createState() =>
      _CommunityDetailScreenState();
}

class _CommunityDetailScreenState extends ConsumerState<CommunityDetailScreen> {
  bool _busy = false;
  bool _inviteTried = false;
  String? _inviteCodeCache;
  String _namesKey = '';
  Future<Map<String, String>>? _namesFuture;
  // Streams created once: demo async* streams are
  // single-subscription, so recreating them in build() and
  // resubscribing on every rebuild can double-listen and throw
  // (seen live on the announcements section).
  late final Stream<CommunityModel?> _communityStream;
  late final Stream<List<CommunityJoinRequest>> _joinRequestsStream;
  late final Stream<List<CommunityAnnouncement>> _announcementsStream;
  late final Stream<List<RequestModel>> _listingsStream;
  bool _ownerBackfillTried = false;
  int _visibleListings = PageSizes.communityReveal;
  bool _loadingMoreListings = false;
  int _autoLoadsUsed = 0;
  final Set<String> _sweepTried = {};
  StreamSubscription<List<RequestModel>>? _sweepSub;
  StreamSubscription<List<ApplicationModel>>? _appsSub;
  final Map<String, String> _myStatusByListing = {};
  // Admins may delete any community (rules allow it; needed to
  // clean up orphaned test communities whose owner account is
  // gone). Edit stays owner-only.
  late final Future<bool> _isAdmin;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(communityRepositoryProvider);
    // Admin identity is the real Firebase uid, never the demo uid.
    _isAdmin =
        ref.read(moderationRepositoryProvider).isAdmin(currentFirebaseUid());
    _communityStream = repo.watchCommunity(widget.communityId);
    _joinRequestsStream = repo.watchJoinRequests(widget.communityId);
    _announcementsStream = repo.watchAnnouncements(widget.communityId);
    _listingsStream = repo.watchCommunityListings(widget.communityId);
    _appsSub = ref
        .read(applicationRepositoryProvider)
        .watchApplications(_uid)
        .listen((apps) {
      if (!mounted) return;
      setState(() {
        _myStatusByListing
          ..clear()
          ..addEntries(apps
              .where((a) => a.applicantId == _uid)
              .map((a) => MapEntry(a.requestId, a.status)));
      });
    }, onError: (_) {});
    // Encountering expired listings here sweeps them (any member
    // can flip open -> expired; rules verify the instant).
    _sweepSub = repo.watchCommunityListings(widget.communityId).listen((list) {
      for (final r
          in sweepCandidates(list, DateTime.now(), alreadyTried: _sweepTried)) {
        _sweepTried.add(r.id);
        ref.read(requestRepositoryProvider).sweepExpiredListing(r,
            actorId: _uid, actorName: communityActorName());
      }
    }, onError: (_) {});
    // Legacy community whose memberIds never seeded the owner:
    // backfill once so every member-gated query (feed, chat,
    // announcements) includes them; rules allow owner self-add.
    // Separate stream instance: demo streams are single-subscription.
    repo.watchCommunity(widget.communityId).first.then((c) {
      if (c == null || _ownerBackfillTried) return;
      _ownerBackfillTried = true;
      if (c.ownerId == _uid && !c.memberIds.contains(_uid)) {
        repo.join(widget.communityId, _uid).catchError((_) {});
      }
    }).catchError((_) {});
  }

  String get _uid => communityUid();

  @override
  void dispose() {
    _sweepSub?.cancel();
    _appsSub?.cancel();
    super.dispose();
  }

  Future<void> _loadMoreListings() async {
    final repo = ref.read(communityRepositoryProvider);
    if (_loadingMoreListings ||
        !repo.hasMoreCommunityListings(widget.communityId)) {
      return;
    }
    setState(() => _loadingMoreListings = true);
    try {
      await repo.loadMoreCommunityListings(widget.communityId);
      if (mounted) {
        setState(() => _visibleListings += PageSizes.communityReveal);
      }
    } finally {
      if (mounted) setState(() => _loadingMoreListings = false);
    }
  }

  Future<void> _run(Future<void> Function() action, {String? errorText}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              errorText ?? AppLocalizations.of(context)!.communityJoinFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Map<String, String>> _memberNames(CommunityModel c) async {
    final repo = ref.read(userRepositoryProvider);
    final names = <String, String>{};
    // Bounded: names for the first 50 members (owner first).
    final ids = [
      c.ownerId,
      ...c.memberIds.where((id) => id != c.ownerId),
    ].take(50);
    await Future.wait(ids.map((id) async {
      try {
        final user = await repo.getUser(id);
        if (user != null && user.name.isNotEmpty) names[id] = user.name;
      } catch (_) {}
    }));
    // Live profile name wins; the denormalized ownerName is only
    // a fallback (it goes stale when the owner renames).
    if (c.ownerName.isNotEmpty) {
      names.putIfAbsent(c.ownerId, () => c.ownerName);
    }
    return names;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return StreamBuilder<CommunityModel?>(
      stream: _communityStream,
      builder: (context, snap) {
        final community = snap.data;
        return Scaffold(
          appBar: AppBar(
            title: Text(community?.name ?? l10n.communitiesTitle),
            actions: [
              if (community != null)
                FutureBuilder<bool>(
                  future: _isAdmin,
                  builder: (context, adminSnap) {
                    final owner = community.isOwner(_uid);
                    if (!owner && adminSnap.data != true) {
                      return const SizedBox.shrink();
                    }
                    return PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') {
                          showCommunityForm(context, ref, existing: community);
                        } else if (v == 'delete') {
                          _confirmDelete(community);
                        }
                      },
                      itemBuilder: (_) => [
                        if (owner)
                          PopupMenuItem(
                              value: 'edit', child: Text(l10n.editCommunity)),
                        PopupMenuItem(
                            value: 'delete', child: Text(l10n.deleteCommunity)),
                      ],
                    );
                  },
                ),
            ],
          ),
          body: community == null
              ? (snap.hasError || snap.connectionState == ConnectionState.active
                  ? Center(
                      child: EmptyState(
                        icon: Icons.groups_outlined,
                        title: l10n.noCommunitiesFound,
                        hint: l10n.noCommunitiesHint,
                      ),
                    )
                  : Center(
                      child: CircularProgressIndicator(
                          semanticsLabel:
                              AppLocalizations.of(context)!.commonLoading)))
              : _buildBody(context, community),
        );
      },
    );
  }

  Future<void> _confirmDelete(CommunityModel community) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.deleteCommunity),
        content: Text(l10n.deleteCommunityBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() async {
      // Admin deleting someone else's community is audited.
      if (!community.isOwner(_uid)) {
        await ref.read(moderationRepositoryProvider).grantAdminAccess(
              adminUid: currentFirebaseUid(),
              reportId: '',
              targetType: 'community',
              targetId: community.id,
              communityId: community.id,
              action: 'deleteCommunity',
            );
      }
      await ref.read(communityRepositoryProvider).deleteCommunity(community.id);
      if (mounted) Navigator.of(context).pop();
    }, errorText: l10n.deleteCommunityFailed);
  }

  Widget _buildBody(BuildContext context, CommunityModel c) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    final member = c.isMember(_uid);
    final owner = c.isOwner(_uid);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    child: const Icon(Icons.groups_rounded,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 15, color: Colors.white70),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                c.areaLabel,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.white70),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (c.description.isNotEmpty) ...[
                const SizedBox(height: 14),
                TranslatableText(
                  original: c.description,
                  style: const TextStyle(
                      fontSize: 13.5, height: 1.45, color: Colors.white),
                  mutedColor: Colors.white70,
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.people_outline_rounded,
                      size: 17, color: Colors.white70),
                  const SizedBox(width: 6),
                  Text(
                    l10n.communityMembersCount(c.memberCount),
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                  LiveName(
                    uid: c.ownerId,
                    fallback: c.ownerName,
                    builder: (ownerName) => ownerName.isEmpty
                        ? const SizedBox.shrink()
                        : Flexible(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14),
                              child: Text(
                                '${l10n.communityOwner}: $ownerName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, color: Colors.white70),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
              if (c.isApproval) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.how_to_reg_rounded,
                        size: 16, color: Colors.white70),
                    const SizedBox(width: 6),
                    Text(l10n.approvalBadge,
                        style: const TextStyle(
                            fontSize: 12.5, color: Colors.white70)),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _buildJoinArea(context, c, member: member, owner: owner),
            ],
          ),
        ),
        if (member) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => CommunityChatScreen(community: c)),
              ),
              icon: const Icon(Icons.forum_rounded, size: 19),
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.communityChat),
                  const SizedBox(width: 8),
                  CommunityUnreadBadge(communityId: c.id, uid: _uid),
                ],
              ),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50)),
            ),
          ),
        ],
        if (c.isLeader(_uid)) ...[
          const SizedBox(height: 22),
          _sectionHeader(context, l10n.joinRequestsTitle),
          _buildJoinRequests(context, c),
          const SizedBox(height: 22),
          _sectionHeader(context, l10n.communityInviteTitle),
          _buildInvite(context, c),
        ],
        const SizedBox(height: 22),
        _sectionHeader(
          context,
          l10n.communityAnnouncements,
          action: c.canAnnounce(_uid)
              ? TextButton.icon(
                  onPressed: () => _postAnnouncement(c),
                  icon: const Icon(Icons.campaign_outlined, size: 18),
                  label: Text(l10n.postAnnouncement),
                )
              : null,
        ),
        if (!member)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 18, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.announcementsMembersOnly,
                      style: TextStyle(fontSize: 13, color: muted)),
                ),
              ],
            ),
          )
        else
          _buildAnnouncements(context, c),
        const SizedBox(height: 22),
        _sectionHeader(context, l10n.communityListings),
        _buildListings(context, c),
        const SizedBox(height: 22),
        _sectionHeader(context, l10n.communityMembersTitle),
        _buildMembers(context, c),
      ],
    );
  }

  /// Join/leave area in the header card. Open community: one-tap
  /// join. Approval community: request -> pending (withdrawable)
  /// or rejected (retry), plus invite-code entry that joins
  /// immediately. A deep-link code is tried once automatically.
  Widget _buildJoinArea(BuildContext context, CommunityModel c,
      {required bool member, required bool owner}) {
    final l10n = AppLocalizations.of(context)!;
    if (owner) return const SizedBox.shrink();
    if (member) {
      return SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _busy ? null : () => _confirmLeave(c),
          icon: const Icon(Icons.logout_rounded, size: 18),
          label: Text(l10n.leaveCommunity),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
            minimumSize: const Size.fromHeight(46),
          ),
        ),
      );
    }
    // Deep-link invite code: try once, silently fall back to the
    // normal flow when the code is stale/invalid.
    if (!_inviteTried && widget.inviteCode.isNotEmpty) {
      _inviteTried = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _joinWithCode(c, widget.inviteCode, silent: true);
      });
    }
    if (!c.isApproval) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: _busy ? null : () => _requestJoin(c),
            icon: const Icon(Icons.group_add_rounded, size: 18),
            label: Text(l10n.joinCommunity),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size.fromHeight(46),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : () => _enterInviteCode(c),
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: Text(l10n.haveInviteCode),
          ),
        ],
      );
    }
    return StreamBuilder<CommunityJoinRequest?>(
      stream:
          ref.watch(communityRepositoryProvider).watchMyJoinRequest(c.id, _uid),
      builder: (context, snap) {
        final request = snap.data;
        if (request != null && request.isPending) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.hourglass_top_rounded,
                      size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(l10n.joinPending,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ],
              ),
              const SizedBox(height: 6),
              Text(l10n.joinPendingHint,
                  style:
                      const TextStyle(fontSize: 12.5, color: Colors.white70)),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _busy
                    ? null
                    : () => _run(() => ref
                        .read(communityRepositoryProvider)
                        .cancelJoinRequest(c.id, _uid)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(l10n.cancelJoinRequest),
              ),
              TextButton(
                onPressed: _busy ? null : () => _enterInviteCode(c),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: Text(l10n.haveInviteCode),
              ),
            ],
          );
        }
        final rejected = request != null && request.isRejected;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rejected) ...[
              Text(l10n.joinRejected,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              const SizedBox(height: 6),
              Text(l10n.joinRejectedHint,
                  style:
                      const TextStyle(fontSize: 12.5, color: Colors.white70)),
              const SizedBox(height: 10),
            ],
            FilledButton.icon(
              onPressed: _busy ? null : () => _requestJoin(c),
              icon: const Icon(Icons.group_add_rounded, size: 18),
              label: Text(l10n.requestToJoin),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
                minimumSize: const Size.fromHeight(46),
              ),
            ),
            TextButton(
              onPressed: _busy ? null : () => _enterInviteCode(c),
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              child: Text(l10n.haveInviteCode),
            ),
          ],
        );
      },
    );
  }

  Future<void> _requestJoin(CommunityModel c) async {
    final l10n = AppLocalizations.of(context)!;
    await _run(() async {
      final joined = await ref.read(communityRepositoryProvider).requestJoin(
            communityId: c.id,
            uid: _uid,
            name: communityActorName(),
          );
      if (!joined && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.joinRequestSent)));
      }
    });
  }

  Future<void> _joinWithCode(CommunityModel c, String code,
      {bool silent = false}) async {
    final l10n = AppLocalizations.of(context)!;
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(communityRepositoryProvider).requestJoin(
            communityId: c.id,
            uid: _uid,
            name: communityActorName(),
            inviteCode: code,
          );
    } catch (_) {
      if (mounted && !silent) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.inviteCodeInvalid)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enterInviteCode(CommunityModel c) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(l10n.haveInviteCode),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.inviteCodeLabel,
            hintText: 'ABCD-EFGH-JK',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.joinWithCode)),
        ],
      ),
    );
    if (ok == true && mounted && controller.text.trim().isNotEmpty) {
      await _joinWithCode(c, controller.text.trim());
    }
  }

  Future<void> _confirmLeave(CommunityModel c) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.leaveCommunity),
        content: Text(l10n.leaveCommunityConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.leaveCommunity)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() => ref.read(communityRepositoryProvider).leave(c.id, _uid));
  }

  Future<void> _confirmRemoveMember(CommunityModel c, String memberId) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.removeMember),
        content: Text(l10n.removeMemberConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.removeMember)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() => ref.read(communityRepositoryProvider).removeMember(
          c.id,
          memberId,
          actorId: _uid,
          actorName: communityActorName(),
        ));
  }

  /// Owner/moderator approval queue.
  Widget _buildJoinRequests(BuildContext context, CommunityModel c) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    return StreamBuilder<List<CommunityJoinRequest>>(
      stream: _joinRequestsStream,
      builder: (context, snap) {
        final pending = (snap.data ?? const <CommunityJoinRequest>[])
            .where((r) => r.isPending)
            .toList();
        if (pending.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.noJoinRequests,
                style: TextStyle(fontSize: 13, color: muted)),
          );
        }
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < pending.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, color: AppColors.borderOf(context)),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary
                        .withOpacity(AppColors.isDark(context) ? 0.25 : 0.12),
                    child: LiveName(
                      uid: pending[i].uid,
                      fallback: pending[i].name,
                      builder: (name) => Text(
                        (name.isEmpty ? '?' : name)
                            .substring(0, 1)
                            .toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryOf(context),
                        ),
                      ),
                    ),
                  ),
                  title: LiveName(
                    uid: pending[i].uid,
                    fallback: pending[i].name,
                    builder: (name) => Text(
                      name.isEmpty ? l10n.userFallback : name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textOf(context),
                      ),
                    ),
                  ),
                  subtitle: Text(
                    '${pending[i].createdAt.day}.${pending[i].createdAt.month}.${pending[i].createdAt.year}',
                    // Trailing actions squeeze this column; never
                    // wrap the date mid-number.
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.commonReject,
                        icon: Icon(Icons.close_rounded, color: muted),
                        onPressed: _busy
                            ? null
                            : () => _run(() => ref
                                .read(communityRepositoryProvider)
                                .rejectJoinRequest(
                                  communityId: c.id,
                                  requesterId: pending[i].uid,
                                  actorId: _uid,
                                  actorName: communityActorName(),
                                )),
                      ),
                      FilledButton(
                        // Compact padding so name + date keep room.
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          minimumSize: const Size(0, 44),
                        ),
                        onPressed: _busy
                            ? null
                            : () => _run(() => ref
                                .read(communityRepositoryProvider)
                                .approveJoinRequest(
                                  communityId: c.id,
                                  requesterId: pending[i].uid,
                                  actorId: _uid,
                                  actorName: communityActorName(),
                                )),
                        child: Text(l10n.approveJoin),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// Leader invite tools: code + QR link, copy text, poster,
  /// regenerate / disable. The code itself is fetched from the
  /// private invite doc (never on the public community doc).
  Widget _buildInvite(BuildContext context, CommunityModel c) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    _inviteCodeCache ??= c.inviteCode.isNotEmpty ? c.inviteCode : null;
    if (_inviteCodeCache == null) {
      ref.read(communityRepositoryProvider).getInviteCode(c.id).then((code) {
        if (mounted) setState(() => _inviteCodeCache = code);
      }).catchError((_) {
        if (mounted) setState(() => _inviteCodeCache = '');
      });
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
            child: CircularProgressIndicator(
                semanticsLabel: AppLocalizations.of(context)!.commonLoading)),
      );
    }
    final code = _inviteCodeCache!;
    final url = communityInviteUrl(c.id, code);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.communityInviteHint,
              style: TextStyle(fontSize: 12.5, height: 1.4, color: muted)),
          const SizedBox(height: 14),
          if (code.isEmpty)
            Text(l10n.codeDisabled,
                style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textOf(context)))
          else ...[
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderOf(context)),
                ),
                child: QrImageView(
                  data: url,
                  size: 168,
                  backgroundColor: Colors.white,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: AppColors.primaryDark,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: AppColors.primaryDark,
                  ),
                  semanticsLabel: url,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SelectableText(
              code,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppColors.textOf(context),
              ),
            ),
            const SizedBox(height: 4),
            SelectableText(
              url,
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 12, color: AppColors.primaryOf(context)),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(
                    text: l10n.communityInviteMessage(c.name, url, code)));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.inviteLinkCopied)));
                }
              },
              icon: const Icon(Icons.share_rounded, size: 18),
              label: Text(l10n.copyInviteText),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CommunityPosterScreen(community: c, inviteCode: code),
                ),
              ),
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: Text(l10n.openPoster),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _regenerateCode(c),
                  icon: const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(l10n.regenerateCode),
                ),
              ),
              if (code.isNotEmpty) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _run(() async {
                              await ref
                                  .read(communityRepositoryProvider)
                                  .disableInviteCode(c.id);
                              if (mounted) {
                                setState(() => _inviteCodeCache = '');
                              }
                            }),
                    icon: const Icon(Icons.block_rounded, size: 17),
                    label: Text(l10n.disableCode),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _regenerateCode(CommunityModel c) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.regenerateCode),
        content: Text(l10n.regenerateCodeConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.regenerateCode)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() async {
      final code = await ref
          .read(communityRepositoryProvider)
          .regenerateInviteCode(c.id);
      if (mounted) setState(() => _inviteCodeCache = code);
    });
  }

  Widget _sectionHeader(BuildContext context, String title, {Widget? action}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textOf(context),
            ),
          ),
        ),
        if (action != null) action,
      ],
    );
  }

  Widget _buildAnnouncements(BuildContext context, CommunityModel c) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    return StreamBuilder<List<CommunityAnnouncement>>(
      stream: _announcementsStream,
      builder: (context, snap) {
        final items = snap.data ?? const <CommunityAnnouncement>[];
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.noAnnouncements,
                style: TextStyle(fontSize: 13, color: muted)),
          );
        }
        return Column(
          children: [
            for (final a in items)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary
                      .withOpacity(AppColors.isDark(context) ? 0.16 : 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border:
                      Border.all(color: AppColors.primary.withOpacity(0.30)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.campaign_rounded,
                            size: 19, color: AppColors.primaryOf(context)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TranslatableText(
                            original: a.title,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textOf(context),
                            ),
                            mutedColor: muted,
                          ),
                        ),
                        if (a.authorId == _uid || c.canAnnounce(_uid))
                          IconButton(
                            tooltip: l10n.commonDelete,
                            icon: Icon(Icons.delete_outline_rounded,
                                size: 19, color: muted),
                            onPressed: _busy
                                ? null
                                : () => _run(() => ref
                                    .read(communityRepositoryProvider)
                                    .deleteAnnouncement(c.id, a.id)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TranslatableText(
                      original: a.body,
                      style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppColors.textOf(context)),
                      mutedColor: muted,
                    ),
                    const SizedBox(height: 8),
                    LiveName(
                      uid: a.authorId,
                      fallback: a.authorName,
                      builder: (authorName) => Text(
                        '$authorName · ${a.createdAt.day}.${a.createdAt.month}.${a.createdAt.year}',
                        style: TextStyle(fontSize: 11.5, color: muted),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _postAnnouncement(CommunityModel c) async {
    final l10n = AppLocalizations.of(context)!;
    final title = TextEditingController();
    final body = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(l10n.postAnnouncement),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: title,
                  maxLength: 120,
                  decoration:
                      InputDecoration(labelText: l10n.announcementTitle),
                  onChanged: (_) => setLocal(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: body,
                  maxLength: 2000,
                  maxLines: 5,
                  minLines: 3,
                  decoration: InputDecoration(labelText: l10n.announcementBody),
                  onChanged: (_) => setLocal(() {}),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.commonCancel)),
            FilledButton(
              onPressed: title.text.trim().isEmpty || body.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(ctx, true),
              child: Text(l10n.commonSend),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    await _run(() => ref.read(communityRepositoryProvider).postAnnouncement(
          communityId: c.id,
          authorId: _uid,
          authorName: communityActorName(),
          title: title.text,
          body: body.text,
        ));
  }

  Widget _buildListings(BuildContext context, CommunityModel c) {
    final l10n = AppLocalizations.of(context)!;
    // Members-only section, like announcements/chat: a
    // non-member never sees listing cards here (community-only
    // listings are already filtered by the feed/rules; locking
    // the whole section also keeps public-tagged listings from
    // looking like a leak on the community page).
    if (!c.isMember(_uid)) {
      final muted = AppColors.mutedOf(context);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(Icons.lock_outline_rounded, size: 18, color: muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n.communityListingsMembersOnly,
                  style: TextStyle(fontSize: 13, color: muted)),
            ),
          ],
        ),
      );
    }
    return StreamBuilder<List<RequestModel>>(
      stream: _listingsStream,
      builder: (context, snap) {
        final items = (snap.data ?? const <RequestModel>[])
            .where((r) =>
                r.communityId == c.id &&
                // Own listings always show to their owner here
                // (even expired/closed, so they can find and
                // republish them); other members' listings only
                // while open and unexpired.
                (r.ownerId == _uid ||
                    (r.isOpen &&
                        !r.isExpired &&
                        // Safety net for listings tagged before
                        // the detach-on-removal fix: a non-member's
                        // listing never shows in the community feed.
                        c.isMember(r.ownerId))))
            .toList();
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l10n.noCommunityListings,
                style:
                    TextStyle(fontSize: 13, color: AppColors.mutedOf(context))),
          );
        }
        // Cursor pagination: reveal window over loaded listings,
        // show-more fetches the next page. Auto-load (bounded)
        // when filtering (own vs others' open) leaves too few.
        final repo = ref.read(communityRepositoryProvider);
        if (shouldAutoLoadMore(
          filtersActive: true,
          resultCount: items.length,
          revealWindow: PageSizes.communityReveal,
          hasMore: repo.hasMoreCommunityListings(widget.communityId),
          loadingMore: _loadingMoreListings,
          autoLoadsUsed: _autoLoadsUsed,
        )) {
          _autoLoadsUsed++;
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _loadMoreListings());
        }
        final visible =
            _visibleListings < items.length ? _visibleListings : items.length;
        final hasMore = visible < items.length ||
            repo.hasMoreCommunityListings(widget.communityId);
        return Column(
          children: [
            for (final r in items.take(visible))
              RequestCard(
                request: r,
                isOwn: r.ownerId == _uid,
                myStatus: _myStatusByListing[r.id],
                onStatusTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => RequestDetailScreen(request: r)),
                ),
                showInterestButton: r.ownerId != _uid,
                onInterest: () => showInterestFlow(
                  context,
                  ref,
                  r,
                  uid: _uid,
                  actorName: communityActorName(),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => RequestDetailScreen(request: r)),
                ),
              ),
            if (hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: OutlinedButton(
                  onPressed: _loadingMoreListings
                      ? null
                      : () {
                          if (visible < items.length) {
                            setState(() =>
                                _visibleListings += PageSizes.communityReveal);
                          } else {
                            _loadMoreListings();
                          }
                        },
                  child: _loadingMoreListings
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.feedShowMore(PageSizes.communityReveal)),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMembers(BuildContext context, CommunityModel c) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    final key = c.memberIds.join(',');
    if (key != _namesKey) {
      _namesKey = key;
      _namesFuture = _memberNames(c);
    }
    return FutureBuilder<Map<String, String>>(
      future: _namesFuture,
      builder: (context, snap) {
        final names = snap.data ?? const <String, String>{};
        final ids = [
          c.ownerId,
          ...c.memberIds.where((id) => id != c.ownerId),
        ];
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Column(
            children: [
              for (var i = 0; i < ids.length; i++) ...[
                if (i > 0)
                  Divider(height: 1, color: AppColors.borderOf(context)),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary
                        .withOpacity(AppColors.isDark(context) ? 0.25 : 0.12),
                    child: Text(
                      (names[ids[i]] ?? '?').substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryOf(context),
                      ),
                    ),
                  ),
                  title: Text(
                    names[ids[i]] ?? l10n.userFallback,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOf(context),
                    ),
                  ),
                  subtitle: c.isOwner(ids[i])
                      ? Text(l10n.communityOwner,
                          style: TextStyle(fontSize: 12, color: muted))
                      : c.isModerator(ids[i])
                          ? Text(l10n.communityModerator,
                              style: TextStyle(fontSize: 12, color: muted))
                          : null,
                  trailing: c.isOwner(_uid) && !c.isOwner(ids[i])
                      ? PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == 'mod') {
                              final mods = c.isModerator(ids[i])
                                  ? c.moderatorIds
                                      .where((m) => m != ids[i])
                                      .toList()
                                  : [...c.moderatorIds, ids[i]];
                              _run(() => ref
                                  .read(communityRepositoryProvider)
                                  .updateCommunity(
                                      c.copyWith(moderatorIds: mods)));
                            } else if (v == 'remove') {
                              _confirmRemoveMember(c, ids[i]);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'mod',
                              child: Text(c.isModerator(ids[i])
                                  ? l10n.removeModerator
                                  : l10n.makeModerator),
                            ),
                            PopupMenuItem(
                              value: 'remove',
                              child: Text(l10n.removeMember),
                            ),
                          ],
                        )
                      : null,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
