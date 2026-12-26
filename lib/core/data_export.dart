import 'dart:convert';

import 'models/application_model.dart';
import 'models/request_model.dart';
import 'models/user_model.dart';

/// Client-side "export my data" payload (Settings → Privacy &
/// safety). Pure builder so it is unit-testable with fake models;
/// the UI gathers the user's own records, then copies the JSON to
/// the clipboard (mobile) or downloads it as a file (web).
///
/// Only the user's own data goes in: profile, listings they own,
/// applications they sent and favorite listing ids. Callers filter
/// the lists; the builder additionally drops anything not owned by
/// [uid] so a caller mistake cannot leak someone else's records
/// into the export.
const int kDataExportSchemaVersion = 1;

Map<String, dynamic> buildDataExport({
  required String uid,
  required UserModel? profile,
  required List<RequestModel> listings,
  required List<ApplicationModel> applications,
  required Set<String> favoriteIds,
  required DateTime exportedAt,
  bool demoMode = false,
}) {
  final myListings = listings.where((r) => r.ownerId == uid).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final myApplications = applications
      .where((a) => a.applicantId == uid)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final favorites = favoriteIds.toList()..sort();
  return {
    'app': 'Elver',
    'schemaVersion': kDataExportSchemaVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'demoMode': demoMode,
    'profile': profile?.toJson(),
    'myListings': myListings.map((r) => r.toJson()).toList(),
    'myApplications': myApplications.map((a) => a.toJson()).toList(),
    'favoriteListingIds': favorites,
    'counts': {
      'myListings': myListings.length,
      'myApplications': myApplications.length,
      'favoriteListingIds': favorites.length,
    },
  };
}

/// Pretty-printed JSON, ready for clipboard or file download.
String encodeDataExport(Map<String, dynamic> export) =>
    const JsonEncoder.withIndent('  ').convert(export);

/// Human-readable size for the confirmation snackbar, e.g. "12.4 KB".
String formatExportSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  return '${(bytes / 1024).toStringAsFixed(1)} KB';
}
