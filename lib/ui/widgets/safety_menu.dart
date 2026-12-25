import 'package:flutter/material.dart';
import '../../core/repositories/safety_repository.dart';
import '../../l10n/app_localizations.dart';

/// Overflow menu with Report / Block for a listing or chat partner.
class SafetyMenu extends StatelessWidget {
  final String listingId;
  final String ownerId;
  final String ownerName;
  final String reporterId;
  final VoidCallback? onBlocked;

  /// When the listing has a photo, the report dialog also offers
  /// the dedicated inappropriate-photo reason for moderation.
  final bool hasPhoto;

  const SafetyMenu({
    super.key,
    required this.listingId,
    required this.ownerId,
    required this.ownerName,
    required this.reporterId,
    this.onBlocked,
    this.hasPhoto = false,
  });

  Future<void> _report(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final reasons = <(String, String)>[
      if (hasPhoto) ('photo', l10n.reportReasonPhoto),
      ('spam', l10n.reportReasonSpam),
      ('inappropriate', l10n.reportReasonInappropriate),
      ('safety', l10n.reportReasonSafety),
      ('other', l10n.reportReasonOther),
    ];
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.reportListingTitle),
        children: reasons
            .map(
              (r) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, r.$1),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(r.$2),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected == null || !context.mounted) return;
    await SafetyRepository().reportListing(
      listingId: listingId,
      ownerId: ownerId,
      reporterId: reporterId,
      reason: selected,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.reportSent)),
    );
  }

  Future<void> _block(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.blockConfirmTitle(ownerName)),
        content: Text(l10n.blockConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.blockUser),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await SafetyRepository().blockUser(
      blockerId: reporterId,
      blockedId: ownerId,
      blockedName: ownerName,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.userBlocked)),
    );
    onBlocked?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (ownerId.isEmpty || ownerId == reporterId) {
      return const SizedBox.shrink();
    }
    final menuColor = Theme.of(context).colorScheme.onSurface;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (v) => v == 'report' ? _report(context) : _block(context),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'report',
          child: Row(
            children: [
              Icon(Icons.flag_outlined, size: 19, color: menuColor),
              const SizedBox(width: 10),
              Text(l10n.report, style: TextStyle(color: menuColor)),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'block',
          child: Row(
            children: [
              Icon(Icons.block_rounded, size: 19, color: menuColor),
              const SizedBox(width: 10),
              Text(l10n.blockUser, style: TextStyle(color: menuColor)),
            ],
          ),
        ),
      ],
    );
  }
}
