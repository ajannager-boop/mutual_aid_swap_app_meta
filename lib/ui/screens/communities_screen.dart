import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_store.dart';
import '../../core/models/community_model.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/empty_state.dart';
import '../widgets/community_unread_badge.dart';
import '../widgets/error_state.dart';
import '../widgets/live_name.dart';
import 'community_detail_screen.dart';

/// Signed-in uid (or the demo uid) for community actions.
String communityUid() =>
    DemoStore.instance.demoMode ? DemoStore.demoUid : currentFirebaseUid();

String communityActorName() => DemoStore.instance.demoMode
    ? DemoStore.instance.profileName
    : (currentFirebaseUser()?.displayName ?? '');

/// Community discovery: my communities first, then the rest, with
/// search over name / approximate area and a create action.
class CommunitiesScreen extends ConsumerStatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  ConsumerState<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends ConsumerState<CommunitiesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final uid = communityUid();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.communitiesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCommunityForm(context, ref),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.createCommunity),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.rocket_launch_rounded,
                      color: Colors.white, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.pilotTemplateTitle,
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white)),
                        const SizedBox(height: 4),
                        Text(l10n.pilotTemplateHint,
                            style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: Colors.white70)),
                        const SizedBox(height: 10),
                        FilledButton(
                          onPressed: () => showCommunityForm(context, ref,
                              pilotTemplate: true),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primaryDark,
                          ),
                          child: Text(l10n.createCommunity),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.communitySearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: AppColors.surfaceOf(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: BorderSide(color: AppColors.borderOf(context)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: BorderSide(color: AppColors.borderOf(context)),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<CommunityModel>>(
              stream: ref.watch(communityRepositoryProvider).watchCommunities(),
              builder: (context, snap) {
                if (snap.hasError) {
                  return ErrorState(onRetry: () => setState(() {}));
                }
                if (!snap.hasData) {
                  return Center(
                      child: CircularProgressIndicator(
                          semanticsLabel:
                              AppLocalizations.of(context)!.commonLoading));
                }
                final all = sortCommunitiesForDiscovery(
                  snap.data!
                      .where((c) => communityMatchesQuery(c, _query))
                      .toList(),
                  uid,
                );
                if (all.isEmpty) {
                  return Center(
                    child: EmptyState(
                      icon: Icons.groups_outlined,
                      title: l10n.noCommunitiesFound,
                      hint: l10n.noCommunitiesHint,
                      actionLabel: l10n.createCommunity,
                      actionIcon: Icons.add_rounded,
                      onAction: () => showCommunityForm(context, ref),
                    ),
                  );
                }
                final mine = all.where((c) => c.isMember(uid)).toList();
                final discover = all.where((c) => !c.isMember(uid)).toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  children: [
                    if (mine.isNotEmpty) ...[
                      _sectionTitle(context, l10n.myCommunities),
                      for (final c in mine) _communityCard(context, c, uid),
                    ],
                    if (discover.isNotEmpty) ...[
                      _sectionTitle(context, l10n.discoverCommunities),
                      for (final c in discover) _communityCard(context, c, uid),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.textOf(context),
        ),
      ),
    );
  }

  Widget _communityCard(BuildContext context, CommunityModel c, String uid) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    final joined = c.isMember(uid);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CommunityDetailScreen(communityId: c.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.groups_rounded,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOf(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined,
                                size: 14, color: muted),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                c.areaLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.5, color: muted),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (joined)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(
                            AppColors.isDark(context) ? 0.25 : 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded,
                              size: 13, color: AppColors.primaryOf(context)),
                          const SizedBox(width: 4),
                          Text(
                            l10n.communityJoined,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryOf(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (c.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  c.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, height: 1.4, color: muted),
                ),
              ],
              const SizedBox(height: 10),
              // Wrap, not Row: members + approval badge + owner
              // overflowed 320dp cards in DE at large text scale.
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.people_outline_rounded, size: 16, color: muted),
                    const SizedBox(width: 5),
                    Text(
                      l10n.communityMembersCount(c.memberCount),
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: muted),
                    ),
                  ]),
                  if (c.isApproval)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.how_to_reg_rounded, size: 16, color: muted),
                      const SizedBox(width: 4),
                      Text(l10n.approvalBadge,
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: muted)),
                    ]),
                  if (joined) CommunityUnreadBadge(communityId: c.id, uid: uid),
                  LiveName(
                    uid: c.ownerId,
                    fallback: c.ownerName,
                    builder: (ownerName) => ownerName.isEmpty
                        ? const SizedBox.shrink()
                        : Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.person_outline_rounded,
                                size: 16, color: muted),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                ownerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12.5, color: muted),
                              ),
                            ),
                          ]),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Create (or owner-edit) a community: name, approximate area label,
/// description. No exact address, no coordinates.
Future<bool?> showCommunityForm(BuildContext context, WidgetRef ref,
    {CommunityModel? existing, bool pilotTemplate = false}) {
  return showDialog<bool>(
    context: context,
    builder: (_) =>
        _CommunityFormDialog(existing: existing, pilotTemplate: pilotTemplate),
  );
}

class _CommunityFormDialog extends ConsumerStatefulWidget {
  final CommunityModel? existing;

  /// Eindhoven neighbourhood pilot starter: prefilled name/area/
  /// description and approval-only joining.
  final bool pilotTemplate;
  const _CommunityFormDialog({this.existing, this.pilotTemplate = false});

  @override
  ConsumerState<_CommunityFormDialog> createState() =>
      _CommunityFormDialogState();
}

class _CommunityFormDialogState extends ConsumerState<_CommunityFormDialog> {
  late final TextEditingController _name;
  late final TextEditingController _area;
  late final TextEditingController _description;
  bool _busy = false;
  bool _submitted = false;
  String _joinMode = 'approval';

  @override
  void initState() {
    super.initState();
    // New communities default to approval-only joining; the
    // owner can switch to open explicitly in the form.
    _joinMode = widget.existing?.joinMode ?? 'approval';
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _area = TextEditingController(text: widget.existing?.areaLabel ?? '');
    _description =
        TextEditingController(text: widget.existing?.description ?? '');
  }

  bool _templateApplied = false;

  void _applyTemplate(AppLocalizations l10n) {
    if (_templateApplied || !widget.pilotTemplate) return;
    _templateApplied = true;
    if (_name.text.isEmpty) _name.text = l10n.pilotTemplateName;
    if (_area.text.isEmpty) _area.text = l10n.pilotTemplateArea;
    if (_description.text.isEmpty) {
      _description.text = l10n.pilotTemplateDescription;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _area.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _submitted = true);
    if (_name.text.trim().isEmpty || _area.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(communityRepositoryProvider);
      final existing = widget.existing;
      if (existing != null) {
        await repo.updateCommunity(existing.copyWith(
          name: _name.text.trim(),
          areaLabel: _area.text.trim(),
          description: _description.text.trim(),
          joinMode: _joinMode,
        ));
      } else {
        await repo.createCommunity(
          ownerId: communityUid(),
          ownerName: communityActorName(),
          name: _name.text,
          areaLabel: _area.text,
          description: _description.text,
          joinMode: _joinMode,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.communitySaveFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _applyTemplate(l10n);
    final isEdit = widget.existing != null;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(isEdit ? l10n.editCommunity : l10n.createCommunity),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _name,
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.communityName,
                hintText: l10n.communityNameHint,
                errorText: _submitted && _name.text.trim().isEmpty
                    ? l10n.communityNameRequired
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _area,
              maxLength: 80,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.communityArea,
                hintText: l10n.communityAreaHint,
                helperMaxLines: 2,
                errorText: _submitted && _area.text.trim().isEmpty
                    ? l10n.communityAreaRequired
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.joinModeLabel,
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOf(context))),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.joinModeOpen),
                  selected: _joinMode == 'open',
                  onSelected: (_) => setState(() => _joinMode = 'open'),
                ),
                ChoiceChip(
                  label: Text(l10n.joinModeApproval),
                  selected: _joinMode == 'approval',
                  onSelected: (_) => setState(() => _joinMode = 'approval'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.joinModeHint,
                style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.mutedOf(context))),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              maxLength: 1000,
              maxLines: 4,
              minLines: 2,
              decoration: InputDecoration(
                labelText: l10n.communityDescription,
                hintText: l10n.communityDescriptionHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _save,
          child: _busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : Text(isEdit ? l10n.commonSave : l10n.create),
        ),
      ],
    );
  }
}
