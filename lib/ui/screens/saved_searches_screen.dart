import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/saved_search.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';
import '../widgets/empty_state.dart';

/// Manage saved searches: tap one to apply it to the feed
/// (returns it via Navigator.pop), delete with the trash button.
/// New matches are checked on app open and land in Notifications.
class SavedSearchesScreen extends ConsumerWidget {
  const SavedSearchesScreen({super.key});

  String get _uid =>
      DemoStore.instance.demoMode ? DemoStore.demoUid : currentFirebaseUid();

  String _label(BuildContext context, SavedSearch s) {
    final l10n = AppLocalizations.of(context)!;
    final parts = <String>[
      if (s.query.trim().isNotEmpty) '"${s.query.trim()}"',
      if (s.category != 'all') localizedCategory(context, s.category),
      if (s.kind == 'request') l10n.filterRequests,
      if (s.kind == 'offer') l10n.filterOffers,
      if (s.radiusKm != null) '${s.radiusKm} km',
    ];
    return parts.isEmpty ? l10n.savedSearches : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedSearches)),
      body: StreamBuilder<List<SavedSearch>>(
        stream: ref.read(personalRepositoryProvider).watchSavedSearches(_uid),
        builder: (context, snap) {
          final searches = snap.data ?? const <SavedSearch>[];
          if (searches.isEmpty) {
            return Center(
              child: EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: l10n.savedSearchEmpty,
                hint: l10n.savedSearchEmptyHint,
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.savedSearchAlertsHint,
                style: TextStyle(
                    fontSize: 12.5, color: AppColors.mutedOf(context)),
              ),
              const SizedBox(height: 12),
              for (final s in searches)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: Icon(Icons.bookmark_rounded,
                        color: AppColors.primaryOf(context)),
                    title: Text(
                      _label(context, s),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: IconButton(
                      tooltip: l10n.commonDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        await ref
                            .read(personalRepositoryProvider)
                            .deleteSavedSearch(_uid, s.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.savedSearchDeleted)),
                          );
                        }
                      },
                    ),
                    onTap: () => Navigator.of(context).pop(s),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
