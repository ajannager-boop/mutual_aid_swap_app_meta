import 'dart:async';
import 'dart:convert';

import 'demo_photo.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../application_flow.dart';
import '../deleted_listings.dart';
import '../categories.dart';
import '../geo.dart';
import '../models/application_model.dart';
import '../models/community_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/request_model.dart';
import '../models/reward_model.dart';
import '../models/user_model.dart';
import '../models/warning_model.dart';
import '../places.dart';
import '../prefs_migration.dart';
import '../saved_search.dart';
import '../chat_presence.dart';
import '../community_succession.dart';
import '../expiry_sweep.dart';

export '../models/notification_model.dart';

/// Demo modu + yerel kalıcılık deposu. Tüm veriler SharedPreferences'ta saklanır.
class DemoStore {
  DemoStore._();
  static final DemoStore instance = DemoStore._();

  static const String demoUid = 'demo-user';
  static const int _schemaVersion = 4;

  SharedPreferences? _prefs;

  bool onboardingSeen = false;
  bool demoMode = false;
  // First-launch language screen shown only when false; existing
  // installs are migrated to true (see prefs_migration.dart).
  bool languageChosen = false;
  // Typing indicator + read receipts privacy toggle (reciprocal).
  bool presenceEnabled = true;
  bool installHintDismissed = false;
  // Referral tag captured from an invite link (?ref=), consumed at
  // signup; '' when none.
  String pendingReferral = '';
  String themeMode = 'light';
  bool remindersEnabled = true;
  bool translateMessages = true;
  String languageCode = ''; // '' = system language

  String profileName = 'Demo Kullanıcı';
  String profileEmail = 'demo@elver.app';
  String profileLocation = 'Eindhoven';
  String profileCountryCode = 'NL';
  String profileCity = 'Eindhoven';
  double? profileLatitude = 51.4416;
  double? profileLongitude = 5.4697;
  List<String> profileSkills = ['bike_repair', 'math', 'home_cooking'];
  String profileBio = '';
  List<String> profileLanguages = ['tr', 'en'];

  final List<RequestModel> requests = [];
  final List<CommunityModel> communities = [];

  /// Community announcements by community id (demo mirror of
  /// communities/{id}/announcements).
  final Map<String, List<CommunityAnnouncement>> announcements = {};
  final List<ApplicationModel> applications = [];
  final Map<String, List<MessageModel>> messages = {};
  final Map<String, List<MessageModel>> groupMessages = {};

  /// Community chat by community id (demo mirror of
  /// communities/{id}/messages) and join requests by community id
  /// (communities/{id}/joinRequests).
  final Map<String, List<MessageModel>> communityMessages = {};
  final Map<String, List<CommunityJoinRequest>> joinRequests = {};
  final List<AppNotification> notifications = [];
  final List<RewardModel> ratings = [];

  /// Blocked user id -> display name (local mirror for feed filtering).
  final Map<String, String> blockedUsers = {};
  final List<Map<String, dynamic>> reports = [];

  /// Moderation bans (demo mirror of Firestore banned/{uid}).
  final Map<String, String> bannedUsers = {};

  /// Admin warnings (demo mirror of users/{uid}/warnings).
  final List<WarningEntry> warnings = [];

  /// Favorite listing ids + chat read markers (demo mirror of
  /// users/{uid}/favorites and users/{uid}/readState).
  final Set<String> favorites = {};
  final Map<String, DateTime> readState = {};

  void setFavorite(String listingId, bool favorite) {
    if (favorite) {
      favorites.add(listingId);
    } else {
      favorites.remove(listingId);
    }
    _prefs?.setStringList('demo_favorites', favorites.toList());
    _notify();
  }

  void markRead(String threadKey) {
    readState[threadKey] = DateTime.now();
    _prefs?.setString('demo_read_state',
        jsonEncode(readState.map((k, v) => MapEntry(k, v.toIso8601String()))));
    _notify();
  }

  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _idSeq = 0;
  Stream<void> get changes => _changes.stream;

  void _notify() {
    _changes.add(null);
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    // Schema guard + additive migration: fills defaults for new
    // keys, never deletes user choices (docs/DATA_CONTINUITY.md).
    final snapshot = <String, Object?>{
      for (final k in _prefs!.getKeys()) k: _prefs!.get(k),
    };
    final migration = migratePrefs(snapshot);
    for (final k in migration.changedKeys) {
      final v = migration.values[k];
      if (v is bool) _prefs!.setBool(k, v);
      if (v is int) _prefs!.setInt(k, v);
      if (v is String) _prefs!.setString(k, v);
    }
    languageChosen = _prefs!.getBool(kLanguageChosenKey) ?? false;
    presenceEnabled = _prefs!.getBool(kPresenceEnabledKey) ?? true;
    installHintDismissed = _prefs!.getBool(kInstallHintDismissedKey) ?? false;
    pendingReferral = _prefs!.getString(kPendingReferralKey) ?? '';
    onboardingSeen = _prefs!.getBool('onboarding_seen') ?? false;
    demoMode = _prefs!.getBool('demo_mode') ?? false;
    themeMode = _prefs!.getString('theme_mode') ?? 'light';
    translateMessages = _prefs!.getBool('translate_messages') ?? true;
    remindersEnabled = _prefs!.getBool('reminders_enabled') ?? true;
    languageCode = _prefs!.getString('language_code') ?? '';

    final profileRaw = _prefs!.getString('demo_profile');
    if (profileRaw != null) {
      try {
        final map = jsonDecode(profileRaw) as Map<String, dynamic>;
        profileName = (map['name'] ?? profileName).toString();
        profileEmail = (map['email'] ?? profileEmail).toString();
        profileLocation = (map['locationLabel'] ?? profileLocation).toString();
        profileCountryCode = (map['countryCode'] ?? '').toString();
        profileCity = (map['city'] ?? '').toString();
        profileLatitude = (map['latitude'] is num)
            ? (map['latitude'] as num).toDouble()
            : null;
        profileLongitude = (map['longitude'] is num)
            ? (map['longitude'] as num).toDouble()
            : null;
        // Migrate legacy district labels / Turkish skill names to codes.
        final legacyPlace = placeByLabel(profileLocation);
        if (legacyPlace != null && profileCity.isEmpty) {
          profileLocation = legacyPlace.city;
          profileCountryCode = legacyPlace.countryCode;
          profileCity = legacyPlace.city;
          profileLatitude = legacyPlace.latitude;
          profileLongitude = legacyPlace.longitude;
        }
        profileSkills = (map['skills'] as List<dynamic>? ?? const [])
            .map((e) => skillCode(e.toString()))
            .toSet()
            .toList();
        profileBio = (map['bio'] ?? '').toString();
        profileLanguages = (map['languages'] as List<dynamic>? ?? const [])
            .map((e) => e.toString())
            .toList();
        // Demo is a showcase: saves from before skills/languages/
        // city existed persisted empty values. Restore the demo
        // defaults instead of showing a hollow profile.
        if (profileSkills.isEmpty) {
          profileSkills = ['bike_repair', 'math', 'home_cooking'];
        }
        if (profileLanguages.isEmpty) profileLanguages = ['tr', 'en'];
        if (profileCity.isEmpty && profileLocation.isNotEmpty) {
          profileCity = profileLocation.split(',').first.trim();
        }
      } catch (_) {}
    }

    _loadList('demo_requests', RequestModel.fromJson, requests);
    _loadList('demo_communities', CommunityModel.fromJson, communities);
    final annRaw = _prefs!.getString('demo_announcements');
    if (annRaw != null) {
      try {
        (jsonDecode(annRaw) as Map<String, dynamic>).forEach((k, v) {
          if (v is List) {
            announcements[k] = v
                .whereType<Map>()
                .map((e) => CommunityAnnouncement.fromJson(
                    Map<String, dynamic>.from(e),
                    communityId: k))
                .toList();
          }
        });
      } catch (_) {}
    }
    _loadList('demo_applications', ApplicationModel.fromJson, applications);
    _loadList('demo_notifications', (m, {id}) => AppNotification.fromJson(m),
        notifications);
    _loadList('demo_ratings', RewardModel.fromJson, ratings);
    final chatFilesRaw = _prefs!.getString('demo_chat_files');
    if (chatFilesRaw != null) {
      try {
        final decoded = jsonDecode(chatFilesRaw);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (v is Map) {
              chatFiles[k.toString()] = Map<String, dynamic>.from(v);
            }
          });
        }
      } catch (_) {}
    }
    // Block mirror is per account: it starts empty on cold start
    // and is filled for the signed-in uid by loadBlocks (or the
    // demo uid in demo mode), never carried across accounts.
    final blockedRaw = _prefs!.getString('blocked_users');
    final photosRaw = _prefs!.getString('demo_listing_photos');
    if (photosRaw != null) {
      try {
        (jsonDecode(photosRaw) as Map<String, dynamic>).forEach((k, v) {
          // Legacy: one base64 string. Current: list of up to 4.
          if (v is List) {
            listingPhotos[k] = v.map((e) => e.toString()).take(4).toList();
          } else if (v.toString().isNotEmpty) {
            listingPhotos[k] = [v.toString()];
          }
        });
      } catch (_) {}
    }
    final chatPhotosRaw = _prefs!.getString('demo_chat_photos');
    if (chatPhotosRaw != null) {
      try {
        (jsonDecode(chatPhotosRaw) as Map<String, dynamic>).forEach((k, v) {
          chatPhotos[k] = v.toString();
        });
      } catch (_) {}
    }
    if (blockedRaw != null && demoMode) {
      // Legacy single-list mirror: only the demo account may adopt
      // it. Real accounts load their own list from Firestore.
      _blockOwnerUid = demoUid;
      try {
        final decoded = jsonDecode(blockedRaw);
        if (decoded is Map) {
          decoded.forEach((k, v) => blockedUsers[k.toString()] = v.toString());
        }
      } catch (_) {}
    }
    final bannedRaw = _prefs!.getString('banned_users');
    if (bannedRaw != null) {
      try {
        (jsonDecode(bannedRaw) as Map<String, dynamic>)
            .forEach((k, v) => bannedUsers[k] = v.toString());
      } catch (_) {}
    }
    _loadList('demo_warnings', (m, {id}) => WarningEntry.fromJson(m), warnings);
    final reportsRaw = _prefs!.getString('demo_reports');
    if (reportsRaw != null) {
      try {
        reports.addAll((jsonDecode(reportsRaw) as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map)));
      } catch (_) {}
    }

    final savedRaw = _prefs!.getString('demo_saved_searches');
    if (savedRaw != null) {
      try {
        savedSearches.addAll((jsonDecode(savedRaw) as List<dynamic>)
            .whereType<Map>()
            .map((e) => SavedSearch.fromJson(Map<String, dynamic>.from(e))));
      } catch (_) {}
    }
    favorites.addAll(_prefs!.getStringList('demo_favorites') ?? const []);
    final readRaw = _prefs!.getString('demo_read_state');
    if (readRaw != null) {
      try {
        (jsonDecode(readRaw) as Map<String, dynamic>).forEach((k, v) {
          final at = DateTime.tryParse(v.toString());
          if (at != null) readState[k] = at;
        });
      } catch (_) {}
    }
    _loadMessageMap('demo_messages', messages);
    _loadMessageMap('demo_group_messages', groupMessages);
    _loadMessageMap('demo_community_messages', communityMessages);
    final joinRaw = _prefs!.getString('demo_join_requests');
    if (joinRaw != null) {
      try {
        (jsonDecode(joinRaw) as Map<String, dynamic>).forEach((k, v) {
          if (v is List) {
            joinRequests[k] = v
                .whereType<Map>()
                .map((e) =>
                    CommunityJoinRequest.fromJson(Map<String, dynamic>.from(e)))
                .toList();
          }
        });
      } catch (_) {}
    }

    // Schema bump must never wipe user data (data-continuity
    // guarantee): older demo data is kept as-is, seed content is
    // topped up idempotently by _seedDemoConnections below, and a
    // newer schema (downgrade) is left untouched.
    final schema = _prefs!.getInt('demo_schema') ?? 1;
    if (schema < _schemaVersion) {
      _prefs!.setInt('demo_schema', _schemaVersion);
    }
    if (requests.isEmpty) {
      _seed();
      _persistRequests();
    }
    // Seed listings created before verified badges existed get the
    // same verified mix as a fresh seed.
    var patchedSeed = false;
    for (var i = 0; i < requests.length; i++) {
      final r = requests[i];
      if (r.id.startsWith('demo-') &&
          r.id != 'demo-3' &&
          r.id != 'demo-7' &&
          r.id != 'demo-own' &&
          !r.ownerVerified) {
        requests[i] = r.copyWith(ownerVerified: false);
        patchedSeed = true;
      }
    }
    if (patchedSeed) _persistRequests();
    _seedDemoConnections();
    _seedBulkListings();
  }

  /// Performance-check seed, only with
  /// --dart-define=DEMO_BULK_LISTINGS=<n>: tops the demo feed up
  /// to n generated listings so pagination/scroll behaviour can
  /// be verified on a device. A normal build (define absent)
  /// removes any bulk listings a perf build persisted, so they
  /// never leak into the real demo.
  static const int _bulkListings = int.fromEnvironment('DEMO_BULK_LISTINGS');

  void _seedBulkListings() {
    final existing =
        requests.where((r) => r.id.startsWith('demo-bulk-')).length;
    if (_bulkListings <= 0) {
      if (existing > 0) {
        requests.removeWhere((r) => r.id.startsWith('demo-bulk-'));
        _persistRequests();
      }
      return;
    }
    if (existing >= _bulkListings) return;
    const titles = [
      'Help with garden cleanup',
      'Borrow a drill for an afternoon',
      'Dutch conversation practice',
      'Ride to the station on Friday',
      'Homemade soup to share',
      'Fix a leaking tap',
      'Maths tutoring for school kids',
      'Dog walking this weekend',
      'Painting a bedroom wall',
      'Bike tyre repair help',
    ];
    const categories = [
      'home_repair',
      'other',
      'education',
      'transport',
      'food',
      'home_repair',
      'education',
      'care',
      'home_repair',
      'vehicle',
    ];
    const names = [
      'Sanne V.',
      'Emre K.',
      'Jonas B.',
      'Ayşe K.',
      'Pieter D.',
      'Elif D.',
      'Marta L.',
      'Tom H.',
      'Fatma S.',
      'Bram J.',
    ];
    final place = placeById('nl-eindhoven')!;
    final now = DateTime.now();
    for (var i = existing; i < _bulkListings; i++) {
      requests.add(RequestModel(
        id: 'demo-bulk-$i',
        ownerId: 'seed-bulk-${i % 25}',
        ownerName: names[i % names.length],
        title: '${titles[i % titles.length]} (${i + 1})',
        description:
            'Generated demo listing for pagination performance checks. '
            'Approximate area only; exact address stays in chat.',
        offerCategory: categories[i % categories.length],
        kind: i.isEven ? 'offer' : 'request',
        locationLabel: place.areaLabel,
        countryCode: place.countryCode,
        city: place.city,
        latitude: place.latitude,
        longitude: place.longitude,
        createdAt: now.subtract(Duration(hours: i + 1)),
        expiresAt: now.add(Duration(days: 7 + (i % 21))),
      ));
    }
    _persistRequests();
  }

  /// One active connection (chat ready), one pending application to the
  /// demo user's own listing (accept flow), so every core flow is
  /// reachable in demo mode without a second device.
  void _seedDemoConnections() {
    // Idempotent per seed id so new demo content (e.g. the group
    // activity) also reaches installs with persisted demo data.
    final now = DateTime.now();
    final eindhoven = placeById('nl-eindhoven')!;
    // Persisted demo listings from before the taxonomy recategorize.
    const seedCategories = {
      'demo-1': ('transport', 'heavy_lifting'),
      'demo-2': ('vehicle', 'bike_repair'),
      'demo-3': ('food', 'grocery_shopping'),
      'demo-4': ('food', 'home_cooking'),
      'demo-5': ('education', 'conversation_practice'),
      'demo-6': ('education', 'math'),
      'demo-7': ('food', 'home_cooking'),
      'demo-8': ('home_repair', 'painting'),
    };
    var migrated = false;
    for (var i = 0; i < requests.length; i++) {
      final seed = seedCategories[requests[i].id];
      if (seed != null && requests[i].offerCategory != seed.$1) {
        requests[i] =
            requests[i].copyWith(offerCategory: seed.$1, subcategory: seed.$2);
        migrated = true;
      }
    }
    if (migrated) _persistRequests();
    // Demo photo for the sofa listing (also for persisted installs).
    listingPhotos.putIfAbsent('demo-1', () => [demoSofaPhotoBase64]);
    final pi = requests.indexWhere((r) => r.id == 'demo-1');
    if (pi != -1 && requests[pi].photoCount != 1) {
      requests[pi] = requests[pi].copyWith(photoCount: 1);
      _persistRequests();
    }
    // Persisted demo-2 from before unlimited offers existed.
    final ui = requests.indexWhere((r) => r.id == 'demo-2');
    if (ui != -1 && requests[ui].capacity != 0) {
      requests[ui] = requests[ui].copyWith(capacity: 0);
      _persistRequests();
    }
    // Persisted demo-group from before participants existed.
    final gi = requests.indexWhere((r) => r.id == 'demo-group');
    if (gi != -1 && requests[gi].participants.isEmpty) {
      requests[gi] = requests[gi].copyWith(
          participants: const ['seed-demo-group', demoUid, 'seed-demo-5']);
      _persistRequests();
    }
    if (!requests.any((r) => r.id == 'demo-own')) {
      requests.add(RequestModel(
        id: 'demo-own',
        ownerId: demoUid,
        ownerName: profileName,
        title: 'Looking for a ladder this weekend',
        description:
            'Need a stable ladder for two hours to clean the gutters. Happy to return the favour with a home-cooked meal.',
        offerCategory: 'other',
        kind: 'request',
        locationLabel: 'Strijp, Eindhoven',
        countryCode: eindhoven.countryCode,
        city: eindhoven.city,
        latitude: eindhoven.latitude,
        longitude: eindhoven.longitude,
        rewardNote: 'Home-cooked meal',
        createdAt: now.subtract(const Duration(hours: 6)),
        expiresAt: now.add(const Duration(days: 5)),
      ));
      _persistRequests();
    }
    if (!requests.any((r) => r.id == 'demo-group')) {
      requests.add(RequestModel(
        id: 'demo-group',
        ownerId: 'seed-demo-group',
        ownerName: 'Elif D.',
        ownerVerified: false, // demo: no verified badges
        title: 'Sunday walking group in Genneper Parken',
        description:
            'Easy 5 km walk, coffee afterwards. Everyone welcome, dogs too. We meet at the main entrance.',
        offerCategory: 'social',
        subcategory: 'walking_buddy',
        kind: 'offer',
        locationLabel: eindhoven.city,
        countryCode: eindhoven.countryCode,
        city: eindhoven.city,
        latitude: eindhoven.latitude,
        longitude: eindhoven.longitude,
        createdAt: now.subtract(const Duration(hours: 10)),
        expiresAt: now.add(const Duration(days: 6)),
        capacity: 8,
        groupActivity: true,
        eventStartsAt: DateTime(now.year, now.month, now.day + 3, 10, 30),
        participants: const ['seed-demo-group', demoUid, 'seed-demo-5'],
      ));
      _persistRequests();
    }
    applications.addAll([
      ApplicationModel(
        id: 'demo-app-group',
        requestId: 'demo-group',
        ownerId: 'seed-demo-group',
        applicantId: demoUid,
        status: 'active',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      ApplicationModel(
        id: 'demo-app-active',
        requestId: 'demo-2',
        ownerId: 'seed-demo-2',
        applicantId: demoUid,
        status: 'active',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      ApplicationModel(
        id: 'demo-app-pending',
        requestId: 'demo-own',
        ownerId: demoUid,
        applicantId: 'seed-demo-7',
        status: 'pending',
        intro: 'Merdivenim var, cumartesi öğleden sonra getirebilirim.',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ]);
    if (!applications.any((a) => a.id == 'demo-app-chatting')) {
      applications.add(ApplicationModel(
        id: 'demo-app-chatting',
        requestId: 'demo-own',
        ownerId: demoUid,
        applicantId: 'seed-demo-5',
        status: 'chatting',
        intro: 'I have a tall ladder and a car, Saturday morning works.',
        createdAt: now.subtract(const Duration(minutes: 40)),
      ));
    }
    // Second waiting person on the same own listing so the
    // Connections grouping (one header, several people) is
    // visible in demo.
    if (!applications.any((a) => a.id == 'demo-app-pending2')) {
      applications.add(ApplicationModel(
        id: 'demo-app-pending2',
        requestId: 'demo-own',
        ownerId: demoUid,
        applicantId: 'seed-demo-8',
        status: 'pending',
        intro: 'Ik heb een uitschuifladder, zondag kan ook.',
        createdAt: now.subtract(const Duration(minutes: 25)),
      ));
    }
    // Status matrix for Connections: every application state is
    // reachable in demo (waiting + finished buckets).
    for (final (id, requestId, ownerId, status, hoursAgo) in [
      ('demo-app-waitlisted', 'demo-1', 'seed-demo-1', 'waitlisted', 5),
      ('demo-app-pending-mine', 'demo-8', 'seed-demo-8', 'pending', 3),
      ('demo-app-rejected', 'demo-3', 'seed-demo-3', 'rejected', 26),
      ('demo-app-not-selected', 'demo-4', 'seed-demo-4', 'not_selected', 30),
      ('demo-app-withdrawn', 'demo-5', 'seed-demo-5', 'withdrawn', 50),
      ('demo-app-removed', 'demo-6', 'seed-demo-6', 'removed', 74),
    ]) {
      if (!applications.any((a) => a.id == id)) {
        applications.add(ApplicationModel(
          id: id,
          requestId: requestId,
          ownerId: ownerId,
          applicantId: demoUid,
          status: status,
          createdAt: now.subtract(Duration(hours: hoursAgo)),
        ));
      }
    }
    messages.putIfAbsent(
        'demo-app-chatting',
        () => [
              MessageModel(
                id: 'demo-msg-chat-1',
                applicationId: 'demo-app-chatting',
                senderId: 'seed-demo-5',
                senderName: 'Jonas B.',
                text: 'Hi! How high are the gutters, roughly?',
                createdAt: now.subtract(const Duration(minutes: 35)),
              ),
            ]);
    groupMessages.putIfAbsent(
        'demo-group',
        () => [
              MessageModel(
                id: 'demo-gm-1',
                applicationId: 'demo-group',
                senderId: 'seed-demo-group',
                senderName: 'Elif D.',
                text: 'Herkese merhaba! Pazar 10:00 ana girişte buluşuyoruz.',
                createdAt: now.subtract(const Duration(hours: 2)),
              ),
              MessageModel(
                id: 'demo-gm-2',
                applicationId: 'demo-group',
                senderId: 'seed-demo-5',
                senderName: 'Jonas B.',
                text: 'I will bring coffee for everyone!',
                createdAt: now.subtract(const Duration(hours: 1)),
              ),
            ]);
    // Two-day thread so day separators, grouped time labels and
    // link styling are visible in demo chat.
    List<MessageModel> demoActiveThread() => [
          MessageModel(
            id: 'demo-msg-0',
            applicationId: 'demo-app-active',
            senderId: 'seed-demo-2',
            text: 'Selam! Bisiklet tamiri için hâlâ müsait misin?',
            createdAt: now.subtract(const Duration(days: 1, hours: 2)),
          ),
          MessageModel(
            id: 'demo-msg-0b',
            applicationId: 'demo-app-active',
            senderId: demoUid,
            text: 'Selam, evet! Sorun neydi tam olarak?',
            createdAt:
                now.subtract(const Duration(days: 1, hours: 1, minutes: 40)),
          ),
          MessageModel(
            id: 'demo-msg-1',
            applicationId: 'demo-app-active',
            senderId: 'seed-demo-2',
            text: 'Merhaba! Bisikletin sorunu ne, lastik mi fren mi?',
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
          MessageModel(
            id: 'demo-msg-2',
            applicationId: 'demo-app-active',
            senderId: demoUid,
            text: 'Arka lastik patlak, iç lastiği aldım. Cumartesi uygun mu?',
            createdAt: now.subtract(const Duration(hours: 3, minutes: -12)),
          ),
          MessageModel(
            id: 'demo-msg-3',
            applicationId: 'demo-app-active',
            senderId: 'seed-demo-2',
            text:
                'Cumartesi olur. Ölçü için şuna baktım: https://example.org/bisiklet-lastik-olcusu — 28 inç doğru mu?',
            createdAt: now.subtract(const Duration(minutes: 40)),
          ),
        ];
    messages.putIfAbsent('demo-app-active', demoActiveThread);
    // Persisted installs from before the richer thread existed.
    final activeThread = messages['demo-app-active']!;
    if (!activeThread.any((m) => m.id == 'demo-msg-0')) {
      messages['demo-app-active'] = demoActiveThread();
      _persistMessages();
    }
    // Completed group so post-event rating is reachable in demo.
    if (!requests.any((r) => r.id == 'demo-group-done')) {
      requests.add(RequestModel(
        id: 'demo-group-done',
        ownerId: 'seed-demo-8',
        ownerName: 'Marta V.',
        ownerVerified: false, // demo: no verified badges
        title: 'Neighbourhood cleanup at the canal',
        description:
            'We cleaned the canal banks together. Thanks everyone who joined!',
        offerCategory: 'social',
        subcategory: '',
        kind: 'offer',
        status: 'closed',
        locationLabel: eindhoven.city,
        countryCode: eindhoven.countryCode,
        city: eindhoven.city,
        latitude: eindhoven.latitude,
        longitude: eindhoven.longitude,
        createdAt: now.subtract(const Duration(days: 3)),
        expiresAt: now.add(const Duration(days: 4)),
        capacity: 6,
        groupActivity: true,
        participants: const ['seed-demo-8', demoUid, 'seed-demo-5'],
      ));
      _persistRequests();
    }
    if (!applications.any((a) => a.id == 'demo-app-group-done')) {
      applications.add(ApplicationModel(
        id: 'demo-app-group-done',
        requestId: 'demo-group-done',
        ownerId: 'seed-demo-8',
        applicantId: demoUid,
        status: 'completed',
        createdAt: now.subtract(const Duration(days: 2)),
      ));
    }
    // Completed 1:1 connection: read-only chat archive with a
    // "message again" reopen request, visible in demo under
    // Connections -> Finished.
    if (!requests.any((r) => r.id == 'demo-done-1to1')) {
      requests.add(RequestModel(
        id: 'demo-done-1to1',
        ownerId: 'seed-demo-7',
        ownerName: 'Ayşe K.',
        title: 'Help hanging a shelf',
        description: 'Two shelves in the hallway, drill needed.',
        offerCategory: 'home_repair',
        subcategory: '',
        kind: 'request',
        status: 'completed',
        locationLabel: eindhoven.city,
        countryCode: eindhoven.countryCode,
        city: eindhoven.city,
        latitude: eindhoven.latitude,
        longitude: eindhoven.longitude,
        createdAt: now.subtract(const Duration(days: 6)),
        expiresAt: now.subtract(const Duration(days: 1)),
        capacity: 1,
        participants: const ['seed-demo-7', demoUid],
      ));
      _persistRequests();
    }
    if (!applications.any((a) => a.id == 'demo-app-done-1to1')) {
      applications.add(ApplicationModel(
        id: 'demo-app-done-1to1',
        requestId: 'demo-done-1to1',
        ownerId: 'seed-demo-7',
        applicantId: demoUid,
        status: 'completed',
        createdAt: now.subtract(const Duration(days: 5)),
      ));
    }
    messages.putIfAbsent(
        'demo-app-done-1to1',
        () => [
              MessageModel(
                id: 'demo-msg-done-1',
                applicationId: 'demo-app-done-1to1',
                senderId: 'seed-demo-7',
                senderName: 'Ayşe K.',
                text: 'Merhaba, raflar için cumartesi uygun mu?',
                createdAt: now.subtract(const Duration(days: 4, hours: 2)),
              ),
              MessageModel(
                id: 'demo-msg-done-2',
                applicationId: 'demo-app-done-1to1',
                senderId: demoUid,
                text: 'Uygun, matkabı getiriyorum. Adres yine aynı sokak mı?',
                createdAt: now.subtract(const Duration(days: 4, hours: 1)),
              ),
              MessageModel(
                id: 'demo-msg-done-3',
                applicationId: 'demo-app-done-1to1',
                senderId: 'seed-demo-7',
                senderName: 'Ayşe K.',
                text: 'Evet, çok teşekkürler! Raflar harika oldu.',
                createdAt: now.subtract(const Duration(days: 3)),
              ),
            ]);
    groupMessages.putIfAbsent(
        'demo-group-done',
        () => [
              MessageModel(
                id: 'demo-gm-done-1',
                applicationId: 'demo-group-done',
                senderId: 'seed-demo-8',
                senderName: 'Marta V.',
                text: 'Gracias a todos! Great work today, see you next month.',
                createdAt: now.subtract(const Duration(days: 1)),
              ),
            ]);
    // Own group with an accepted participant: organizer complete +
    // rate flow is reachable in demo from My listings / Connections.
    if (!requests.any((r) => r.id == 'demo-own-group')) {
      requests.add(RequestModel(
        id: 'demo-own-group',
        ownerId: demoUid,
        ownerName: profileName,
        title: 'Soup distribution at the community centre',
        description:
            'We serve soup for neighbours on Saturday. Helpers welcome for serving and washing up.',
        offerCategory: 'food',
        subcategory: 'home_cooking',
        kind: 'offer',
        locationLabel: eindhoven.city,
        countryCode: eindhoven.countryCode,
        city: eindhoven.city,
        latitude: eindhoven.latitude,
        longitude: eindhoven.longitude,
        createdAt: now.subtract(const Duration(days: 1)),
        expiresAt: now.add(const Duration(days: 5)),
        capacity: 6,
        groupActivity: false,
        repeatWeekly: true,
        participants: const [demoUid, 'seed-demo-5'],
      ));
      _persistRequests();
    }
    if (!applications.any((a) => a.id == 'demo-app-own-group')) {
      applications.add(ApplicationModel(
        id: 'demo-app-own-group',
        requestId: 'demo-own-group',
        ownerId: demoUid,
        applicantId: 'seed-demo-5',
        status: 'active',
        createdAt: now.subtract(const Duration(hours: 20)),
      ));
    }
    groupMessages.putIfAbsent(
        'demo-own-group',
        () => [
              MessageModel(
                id: 'demo-gm-own-1',
                applicationId: 'demo-own-group',
                senderId: 'seed-demo-5',
                senderName: 'Jonas B.',
                text: 'I can bring extra bread rolls!',
                createdAt: now.subtract(const Duration(hours: 5)),
              ),
            ]);
    // Seeded moderation queue (demo only).
    if (!reports.any((r) => r['id'] == 'demo-report-1')) {
      reports.addAll([
        {
          'id': 'demo-report-1',
          'listingId': 'demo-2',
          'ownerId': 'seed-demo-2',
          'reporterId': 'seed-demo-5',
          'reason': 'spam',
          'status': 'open',
          'createdAt': now.subtract(const Duration(hours: 5)).toIso8601String(),
        },
        {
          'id': 'demo-report-2',
          'listingId': 'demo-5',
          'ownerId': 'seed-demo-5',
          'reporterId': 'seed-demo-7',
          'reason': 'inappropriate',
          'status': 'reviewed',
          'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(),
        },
      ]);
      _saveString('demo_reports', jsonEncode(reports));
    }
    // Second open report so bulk selection has something to batch
    // in demo; idempotent like the rest of the seed top-up.
    if (!reports.any((r) => r['id'] == 'demo-report-3')) {
      reports.add({
        'id': 'demo-report-3',
        'listingId': 'demo-5',
        'ownerId': 'seed-demo-5',
        'reporterId': 'seed-demo-2',
        'reason': 'spam',
        'status': 'open',
        'createdAt': now.subtract(const Duration(hours: 2)).toIso8601String(),
      });
      _saveString('demo_reports', jsonEncode(reports));
    }
    // Seeded warnings: one on a reported owner (moderation count
    // chip) and one on the demo user with its inbox notification,
    // so the warned-user view is reachable in demo too.
    if (!warnings.any((w) => w.id == 'demo-warning-1')) {
      warnings.addAll([
        WarningEntry(
          id: 'demo-warning-1',
          userId: 'seed-demo-2',
          adminId: 'demo-admin',
          reason: 'spam',
          note: 'Please do not repost the same listing.',
          reportId: 'demo-report-2',
          listingId: 'demo-2',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        WarningEntry(
          id: 'demo-warning-2',
          userId: demoUid,
          adminId: 'demo-admin',
          reason: 'no_show',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
      ]);
      _persistWarnings();
      if (!notifications.any((n) => n.id == 'demo-notif-warning')) {
        notifications.insert(
            0,
            AppNotification(
              id: 'demo-notif-warning',
              type: NotificationType.adminWarning,
              actorId: 'demo-admin',
              actorName: 'Elver',
              warningReason: 'no_show',
              createdAt: now.subtract(const Duration(days: 1)),
            ));
        _persistNotifications();
      }
    }
    if (notifications.isEmpty) {
      notifications.addAll([
        AppNotification(
          id: 'demo-notif-application',
          type: NotificationType.applicationReceived,
          actorId: 'seed-demo-7',
          actorName: 'Ayşe K.',
          listingId: 'demo-own',
          listingTitle: 'Looking for a ladder this weekend',
          applicationId: 'demo-app-pending',
          createdAt: now.subtract(const Duration(hours: 1)),
        ),
        AppNotification(
          id: 'demo-notif-message',
          type: NotificationType.messageReceived,
          actorId: 'seed-demo-2',
          actorName: 'Emre K.',
          listingId: 'demo-2',
          listingTitle: 'Bisiklet tamiri yapabilirim',
          applicationId: 'demo-app-active',
          createdAt: now.subtract(const Duration(hours: 3)),
        ),
      ]);
      _persistNotifications();
    }
    // Persisted own soup group from before weekly repeat existed.
    // Soup distribution is the canonical many-helpers-but-one-to-one
    // example: capacity 6 with the group-activity toggle OFF, even
    // for demo data persisted before the toggle existed (when
    // capacity > 1 implied group). Walking/cleanup stay group.
    var demoGroupFixed = false;
    for (final (id, group) in [
      ('demo-own-group', false),
      ('demo-group', true),
      ('demo-group-done', true),
    ]) {
      final i = requests.indexWhere((r) => r.id == id);
      if (i != -1 && requests[i].groupActivity != group) {
        requests[i] = requests[i].copyWith(groupActivity: group);
        demoGroupFixed = true;
      }
    }
    final oi = requests.indexWhere((r) => r.id == 'demo-own-group');
    if (oi != -1 && !requests[oi].repeatWeekly) {
      requests[oi] = requests[oi].copyWith(repeatWeekly: true);
      demoGroupFixed = true;
    }
    if (demoGroupFixed) _persistRequests();

    // Seed communities: one the demo user owns (announcements,
    // moderators, member listings) and one to discover/join.
    // Idempotent by id, like the rest of the seed top-up.
    if (!communities.any((c) => c.id == 'demo-community-strijp')) {
      communities.add(CommunityModel(
        id: 'demo-community-strijp',
        name: 'Strijp Neighbours',
        areaLabel: 'Strijp, Eindhoven',
        description:
            'Neighbours around Strijp helping each other with groceries, '
            'small repairs, shared meals and lifts. Approximate area only '
            '— exact addresses stay in chat.',
        ownerId: demoUid,
        ownerName: profileName,
        moderatorIds: const ['seed-demo-2'],
        memberIds: const [
          demoUid,
          'seed-demo-1',
          'seed-demo-2',
          'seed-demo-4',
          'seed-demo-5',
          'seed-demo-7'
        ],
        createdAt: now.subtract(const Duration(days: 21)),
        joinMode: 'open',
        inviteCode: 'STRP-DEMO-26',
      ));
      _persistCommunities();
    }
    if (!communities.any((c) => c.id == 'demo-community-bikes')) {
      communities.add(CommunityModel(
        id: 'demo-community-bikes',
        name: 'Eindhoven Bike Helpers',
        areaLabel: 'Eindhoven',
        description: 'Flat tyres, loose brakes, borrowed pumps: bike help from '
            'people nearby. Bring your own parts, labour is neighbourly.',
        ownerId: 'seed-demo-2',
        ownerName: 'Emre K.',
        moderatorIds: const [],
        memberIds: const ['seed-demo-2', 'seed-demo-5', 'seed-demo-8'],
        createdAt: now.subtract(const Duration(days: 9)),
        joinMode: 'approval',
        inviteCode: 'BIKE-DEMO-26',
      ));
      _persistCommunities();
    }
    // Persisted seed communities from before join modes/invite
    // codes: top up once (empty invite code marks pre-feature data).
    var toppedUp = false;
    for (var i = 0; i < communities.length; i++) {
      final c = communities[i];
      if (c.inviteCode.isNotEmpty) continue;
      if (c.id == 'demo-community-strijp') {
        communities[i] = c.copyWith(inviteCode: 'STRP-DEMO-26');
        toppedUp = true;
      } else if (c.id == 'demo-community-bikes') {
        communities[i] =
            c.copyWith(inviteCode: 'BIKE-DEMO-26', joinMode: 'approval');
        toppedUp = true;
      }
    }
    // Seed listing owners (demo-1/demo-4) must be members of
    // Strijp, or the community feed rightly hides their
    // community-only listings as ex-member listings.
    for (var i = 0; i < communities.length; i++) {
      final c = communities[i];
      if (c.id != 'demo-community-strijp') continue;
      final missing = ['seed-demo-1', 'seed-demo-4']
          .where((id) => !c.memberIds.contains(id))
          .toList();
      if (missing.isNotEmpty) {
        communities[i] = c.copyWith(memberIds: [...c.memberIds, ...missing]);
        toppedUp = true;
      }
    }
    if (toppedUp) _persistCommunities();
    void seedAnnouncement(String communityId, CommunityAnnouncement a) {
      final list = announcements.putIfAbsent(communityId, () => []);
      if (!list.any((e) => e.id == a.id)) {
        list.add(a);
        _persistAnnouncements();
      }
    }

    seedAnnouncement(
      'demo-community-strijp',
      CommunityAnnouncement(
        id: 'demo-ann-strijp-1',
        communityId: 'demo-community-strijp',
        authorId: 'seed-demo-2',
        authorName: 'Emre K.',
        title: 'Saturday tool swap at the community centre',
        body: 'Bring tools you can lend and a list of what you need. '
            'Coffee from 10:00, swap table until noon.',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    );
    seedAnnouncement(
      'demo-community-bikes',
      CommunityAnnouncement(
        id: 'demo-ann-bikes-1',
        communityId: 'demo-community-bikes',
        authorId: 'seed-demo-2',
        authorName: 'Emre K.',
        title: 'Winter check evenings',
        body: 'Every Thursday evening we check lights and brakes together. '
            'Join the community to see the details and post your bike.',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    );
    // Tag a few seed listings into the communities so the community
    // feed and the home "my communities" filter have content.
    const seedCommunityOf = {
      'demo-1': ('demo-community-strijp', 'Strijp Neighbours', 'community'),
      'demo-4': ('demo-community-strijp', 'Strijp Neighbours', 'community'),
      'demo-2': ('demo-community-bikes', 'Eindhoven Bike Helpers', 'public'),
    };
    var taggedSeed = false;
    for (var i = 0; i < requests.length; i++) {
      final tag = seedCommunityOf[requests[i].id];
      if (tag != null && requests[i].communityId.isEmpty) {
        requests[i] = requests[i].copyWith(
            communityId: tag.$1, communityName: tag.$2, visibility: tag.$3);
        taggedSeed = true;
      }
    }
    if (taggedSeed) _persistRequests();
    // Seed community chat + a pending join request for the demo
    // owner's community, so chat/pin/approval flows are reachable
    // in demo without a second device.
    void seedCommunityMessage(String communityId, MessageModel m) {
      final list = communityMessages.putIfAbsent(communityId, () => []);
      if (!list.any((e) => e.id == m.id)) {
        list.add(m);
        _persistMessages();
      }
    }

    seedCommunityMessage(
        'demo-community-strijp',
        MessageModel(
          id: 'demo-cmsg-pin',
          applicationId: 'demo-community-strijp',
          senderId: 'seed-demo-2',
          senderName: 'Emre K.',
          text: 'Pinned: tool swap Saturday 10:00 at the community '
              'centre. Bring what you can lend!',
          createdAt: now.subtract(const Duration(days: 2)),
          pinned: true,
        ));
    seedCommunityMessage(
        'demo-community-strijp',
        MessageModel(
          id: 'demo-cmsg-1',
          applicationId: 'demo-community-strijp',
          senderId: 'seed-demo-5',
          senderName: 'Sanne V.',
          text: 'Does anyone have a long ladder for Saturday?',
          createdAt: now.subtract(const Duration(hours: 5)),
        ));
    seedCommunityMessage(
        'demo-community-bikes',
        MessageModel(
          id: 'demo-cmsg-bike-1',
          applicationId: 'demo-community-bikes',
          senderId: 'seed-demo-2',
          senderName: 'Emre K.',
          text: 'Thursday winter check: lights and brakes, bring '
              'your bike from 19:00.',
          createdAt: now.subtract(const Duration(days: 1)),
        ));
    final strijpRequests =
        joinRequests.putIfAbsent('demo-community-strijp', () => []);
    if (!strijpRequests.any((r) => r.uid == 'seed-demo-9')) {
      strijpRequests.add(CommunityJoinRequest(
        uid: 'seed-demo-9',
        name: 'Mila R.',
        createdAt: now.subtract(const Duration(hours: 3)),
      ));
      _persistJoinRequests();
    }
    // Seed favorites so the Favorites segment is not empty in demo.
    if (favorites.isEmpty) {
      favorites.addAll(const ['demo-4', 'demo-group']);
      _prefs?.setStringList('demo_favorites', favorites.toList());
    }
    final seenApps = <String>{};
    applications.retainWhere((a) => seenApps.add(a.id));
    _persistApplications();
    _persistMessages();
  }

  void _loadList<T>(
    String key,
    T Function(Map<String, dynamic>, {String? id}) fromJson,
    List<T> target,
  ) {
    final raw = _prefs!.getString(key);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      // Per-entry isolation: one corrupt/legacy record must not
      // wipe the whole list (previously any bad entry emptied it).
      final loaded = <T>[];
      for (final e in decoded) {
        if (e is! Map) continue;
        try {
          loaded.add(fromJson(Map<String, dynamic>.from(e)));
        } catch (_) {}
      }
      target
        ..clear()
        ..addAll(loaded);
    } catch (_) {}
  }

  void _loadMessageMap(String key, Map<String, List<MessageModel>> target) {
    final raw = _prefs!.getString(key);
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      decoded.forEach((k, v) {
        if (v is! List) return;
        final list = <MessageModel>[];
        for (final e in v) {
          if (e is! Map) continue;
          try {
            list.add(MessageModel.fromJson(Map<String, dynamic>.from(e)));
          } catch (_) {}
        }
        target[k.toString()] = list;
      });
    } catch (_) {}
  }

  void _saveString(String key, String value) {
    _prefs?.setString(key, value);
  }

  void _persistRequests() => _saveString(
      'demo_requests', jsonEncode(requests.map((r) => r.toJson()).toList()));

  void _persistCommunities() => _saveString(
      'demo_communities',
      jsonEncode(communities
          .map((c) => c.toJson()..['inviteCode'] = c.inviteCode)
          .toList()));

  void _persistJoinRequests() => _saveString(
      'demo_join_requests',
      jsonEncode(joinRequests
          .map((k, v) => MapEntry(k, v.map((r) => r.toJson()).toList()))));

  void _persistAnnouncements() => _saveString(
      'demo_announcements',
      jsonEncode(announcements
          .map((k, v) => MapEntry(k, v.map((a) => a.toJson()).toList()))));

  void _persistApplications() => _saveString('demo_applications',
      jsonEncode(applications.map((a) => a.toJson()).toList()));

  void _persistMessages() {
    _saveString(
        'demo_messages',
        jsonEncode(messages
            .map((k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()))));
    _saveString(
        'demo_group_messages',
        jsonEncode(groupMessages
            .map((k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()))));
    _saveString(
        'demo_community_messages',
        jsonEncode(communityMessages
            .map((k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()))));
  }

  void _persistNotifications() => _saveString('demo_notifications',
      jsonEncode(notifications.map((n) => n.toJson()).toList()));

  void _persistRatings() => _saveString(
      'demo_ratings', jsonEncode(ratings.map((r) => r.toJson()).toList()));

  // ---- Safety: blocks + reports ----
  /// Whose block list [blockedUsers] currently mirrors. The mirror
  /// is per account: switching accounts (or signing out) clears it
  /// and loads that account's own persisted list, so one user's
  /// blocks never filter another user's feed on a shared device.
  String _blockOwnerUid = '';
  String get blockOwnerUid => _blockOwnerUid;

  String get _blockedPrefsKey => _blockOwnerUid.isEmpty
      ? 'blocked_users'
      : 'blocked_users_$_blockOwnerUid';

  bool isBlocked(String userId) => blockedUsers.containsKey(userId);

  /// Points the mirror at [uid]'s list ('' = signed out: empty).
  void setBlockOwner(String uid) {
    if (uid == _blockOwnerUid) return;
    _blockOwnerUid = uid;
    blockedUsers.clear();
    if (uid.isNotEmpty) {
      final raw = _prefs?.getString(_blockedPrefsKey) ??
          (uid == demoUid ? _prefs?.getString('blocked_users') : null);
      if (raw != null) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            decoded
                .forEach((k, v) => blockedUsers[k.toString()] = v.toString());
          }
        } catch (_) {}
      }
    }
    _notify();
  }

  /// Replaces the mirror with the authoritative list for [uid]
  /// (Firestore load after sign-in).
  void replaceBlockedUsers(String uid, Map<String, String> blocks) {
    _blockOwnerUid = uid;
    blockedUsers
      ..clear()
      ..addAll(blocks);
    _saveString(_blockedPrefsKey, jsonEncode(blockedUsers));
    _notify();
  }

  void blockUser(String userId, String name) {
    blockedUsers[userId] = name;
    _saveString(_blockedPrefsKey, jsonEncode(blockedUsers));
    _notify();
  }

  void unblockUser(String userId) {
    blockedUsers.remove(userId);
    _saveString(_blockedPrefsKey, jsonEncode(blockedUsers));
    _notify();
  }

  void addReport({
    required String listingId,
    required String ownerId,
    required String reason,
    String targetType = 'listing',
    String targetId = '',
    String scope = '',
    String scopeId = '',
  }) {
    // Deterministic id mirrors Firestore: one open report per
    // reporter + target, repeats collide instead of flooding.
    final id = 'report_${demoUid}_${targetType}_'
        '${targetId.isEmpty ? listingId : targetId}';
    if (reports.any((r) => r['id'] == id)) return;
    reports.add({
      'id': id,
      'listingId': listingId,
      'ownerId': ownerId,
      'reporterId': demoUid,
      'reason': reason,
      'status': 'open',
      'targetType': targetType,
      'targetId': targetId.isEmpty ? listingId : targetId,
      'scope': scope,
      'scopeId': scopeId,
      'createdAt': DateTime.now().toIso8601String(),
    });
    _saveString('demo_reports', jsonEncode(reports));
    _notify();
  }

  void updateReportStatus(String id, String status) {
    for (final r in reports) {
      if (r['id'] == id) r['status'] = status;
    }
    _saveString('demo_reports', jsonEncode(reports));
    _notify();
  }

  /// Bulk moderation: one status for many reports, one notify.
  void updateReportStatuses(Iterable<String> ids, String status) {
    final wanted = ids.toSet();
    for (final r in reports) {
      if (wanted.contains(r['id'])) r['status'] = status;
    }
    _saveString('demo_reports', jsonEncode(reports));
    _notify();
  }

  void _persistWarnings() => _saveString(
      'demo_warnings', jsonEncode(warnings.map((w) => w.toJson()).toList()));

  List<WarningEntry> warningsFor(String userId) =>
      warnings.where((w) => w.userId == userId).toList()
        ..sort((a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));

  /// Admin warning (demo mirror): stored, and delivered to the
  /// demo inbox when the warned user is the demo user.
  WarningEntry addWarning({
    required String userId,
    required String adminId,
    required String reason,
    String note = '',
    String reportId = '',
    String listingId = '',
  }) {
    final warning = WarningEntry(
      id: 'warning-${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      adminId: adminId,
      reason: reason,
      note: note,
      reportId: reportId,
      listingId: listingId,
      createdAt: DateTime.now(),
    );
    warnings.insert(0, warning);
    _persistWarnings();
    if (userId == demoUid) {
      notifications.insert(
          0,
          AppNotification(
            id: 'notif-${warning.id}',
            type: NotificationType.adminWarning,
            actorId: adminId,
            actorName: 'Elver',
            warningReason: reason,
            warningNote: note,
            listingId: listingId,
          ));
      _persistNotifications();
    }
    _notify();
    return warning;
  }

  /// Moderation deletions (demo mirror of the admin rules paths).
  void deleteMessageById(String scope, String scopeId, String messageId) {
    final map = switch (scope) {
      'group' => groupMessages,
      'community' => communityMessages,
      _ => messages,
    };
    map[scopeId]?.removeWhere((m) => m.id == messageId);
    chatPhotos.remove(messageId);
    chatFiles.remove(messageId);
    _saveString('demo_chat_photos', jsonEncode(chatPhotos));
    _saveString('demo_chat_files', jsonEncode(chatFiles));
    _persistMessages();
    _notify();
  }

  void deleteRatingById(String ratingId) {
    ratings.removeWhere((r) => r.id == ratingId);
    _persistRatings();
    _notify();
  }

  void deleteListingPhotoById(String listingId) {
    setListingPhoto(listingId, null);
    final i = requests.indexWhere((r) => r.id == listingId);
    if (i != -1) {
      requests[i] = requests[i].copyWith(photoCount: 0);
      _persistRequests();
    }
    _notify();
  }

  bool isBannedUser(String userId) => bannedUsers.containsKey(userId);

  void banUser(String userId, String name) {
    bannedUsers[userId] = name;
    _saveString('banned_users', jsonEncode(bannedUsers));
    _notify();
  }

  void unbanUser(String userId) {
    bannedUsers.remove(userId);
    _saveString('banned_users', jsonEncode(bannedUsers));
    _notify();
  }

  void _persistProfile() => _saveString(
      'demo_profile',
      jsonEncode({
        'name': profileName,
        'email': profileEmail,
        'locationLabel': profileLocation,
        'countryCode': profileCountryCode,
        'city': profileCity,
        'latitude': profileLatitude,
        'longitude': profileLongitude,
        'skills': profileSkills,
        'bio': profileBio,
        'languages': profileLanguages,
      }));

  // ---- Saved searches (demo mirror of users/{uid}/savedSearches) ----
  final List<SavedSearch> savedSearches = [];

  void _persistSavedSearches() => _saveString('demo_saved_searches',
      jsonEncode(savedSearches.map((e) => e.toJson()).toList()));

  void upsertSavedSearch(SavedSearch search) {
    final i = savedSearches.indexWhere((e) => e.id == search.id);
    if (i == -1) {
      savedSearches.add(search);
    } else {
      savedSearches[i] = search;
    }
    _persistSavedSearches();
    _notify();
  }

  void deleteSavedSearch(String id) {
    savedSearches.removeWhere((e) => e.id == id);
    _persistSavedSearches();
    _notify();
  }

  // ---- Chat presence (demo mirror; in-memory only) ----
  // threadKey (application id or group_<listingId>) -> uid -> state.
  final Map<String, Map<String, ChatPresence>> presence = {};

  void setPresence(String threadKey, String uid, ChatPresence state) {
    presence.putIfAbsent(threadKey, () => {})[uid] = state;
    _notify();
  }

  // ---- Flags ----
  void setOnboardingSeen() {
    onboardingSeen = true;
    _prefs?.setBool('onboarding_seen', true);
  }

  void setDemoMode(bool value) {
    demoMode = value;
    _prefs?.setBool('demo_mode', value);
    setBlockOwner(value ? demoUid : '');
  }

  void setThemeMode(String value) {
    themeMode = value;
    _prefs?.setString('theme_mode', value);
  }

  void setTranslateMessages(bool value) {
    translateMessages = value;
    _prefs?.setBool('translate_messages', value);
  }

  void setRemindersEnabled(bool value) {
    remindersEnabled = value;
    _prefs?.setBool('reminders_enabled', value);
  }

  void setLanguageCode(String value) {
    languageCode = value;
    _prefs?.setString('language_code', value);
  }

  void setLanguageChosen() {
    languageChosen = true;
    _prefs?.setBool(kLanguageChosenKey, true);
  }

  void setPresenceEnabled(bool value) {
    presenceEnabled = value;
    _prefs?.setBool(kPresenceEnabledKey, value);
    _notify();
  }

  void setInstallHintDismissed() {
    installHintDismissed = true;
    _prefs?.setBool(kInstallHintDismissedKey, true);
  }

  void setPendingReferral(String value) {
    pendingReferral = value;
    if (value.isEmpty) {
      _prefs?.remove(kPendingReferralKey);
    } else {
      _prefs?.setString(kPendingReferralKey, value);
    }
  }

  // ---- Profile ----
  UserModel demoUser() {
    const uid = demoUid;
    return UserModel(
      uid: uid,
      name: profileName,
      email: profileEmail,
      skills: List<String>.from(profileSkills),
      bio: profileBio,
      languages: List<String>.from(profileLanguages),
      locationLabel: profileLocation,
      countryCode: profileCountryCode,
      city: profileCity,
      latitude: profileLatitude,
      longitude: profileLongitude,
      rating: ratingFor(uid),
      helpGiven: applications
          .where((a) => a.applicantId == uid && a.status == 'completed')
          .length,
      helpReceived: applications
          .where((a) => a.ownerId == uid && a.status == 'completed')
          .length,
    );
  }

  void saveProfile({
    required String name,
    required String email,
    required String locationLabel,
    String countryCode = '',
    String city = '',
    double? latitude,
    double? longitude,
    required List<String> skills,
    String bio = '',
    List<String> languages = const [],
  }) {
    profileName = name;
    profileEmail = email;
    profileLocation = locationLabel;
    profileCountryCode = countryCode;
    profileCity = city;
    profileLatitude = approximateCoordinateOrNull(latitude);
    profileLongitude = approximateCoordinateOrNull(longitude);
    profileSkills = skills.map(skillCode).toSet().toList();
    profileBio = bio;
    profileLanguages = List<String>.from(languages);
    _propagateProfileName(name);
    _persistProfile();
    _notify();
  }

  /// A rename must reach the denormalized name copies on
  /// everything the demo user already created (listings,
  /// communities, announcements, messages, notifications,
  /// join requests), mirroring the real-mode propagation in
  /// UserRepositoryImpl.saveUser.
  void _propagateProfileName(String name) {
    if (name.isEmpty) return;
    for (var i = 0; i < requests.length; i++) {
      if (requests[i].ownerId == demoUid && requests[i].ownerName != name) {
        requests[i] = requests[i].copyWith(ownerName: name);
      }
    }
    for (var i = 0; i < communities.length; i++) {
      if (communities[i].ownerId == demoUid &&
          communities[i].ownerName != name) {
        communities[i] = communities[i].copyWith(ownerName: name);
      }
    }
    for (final list in announcements.values) {
      for (var i = 0; i < list.length; i++) {
        if (list[i].authorId == demoUid && list[i].authorName != name) {
          list[i] = list[i].copyWith(authorName: name);
        }
      }
    }
    for (final map in [messages, groupMessages, communityMessages]) {
      for (final list in map.values) {
        for (var i = 0; i < list.length; i++) {
          if (list[i].senderId == demoUid && list[i].senderName != name) {
            list[i] = list[i].copyWith(senderName: name);
          }
        }
      }
    }
    for (var i = 0; i < notifications.length; i++) {
      if (notifications[i].actorId == demoUid &&
          notifications[i].actorName != name) {
        notifications[i] = notifications[i].copyWith(actorName: name);
      }
    }
    for (final list in joinRequests.values) {
      for (var i = 0; i < list.length; i++) {
        if (list[i].uid == demoUid && list[i].name != name) {
          list[i] = list[i].copyWith(name: name);
        }
      }
    }
    _persistRequests();
    _persistCommunities();
    _persistAnnouncements();
    _persistMessages();
    _persistNotifications();
    _persistJoinRequests();
  }

  // ---- Requests ----
  List<RequestModel> openRequests() =>
      requests.where((r) => r.isOpen && !r.isExpired).toList();

  RequestModel addRequest({
    required String ownerId,
    required String ownerName,
    required String title,
    required String description,
    required String offerCategory,
    String subcategory = '',
    String kind = 'request',
    required int validDays,
    String locationLabel = '',
    String countryCode = '',
    String city = '',
    double? latitude,
    double? longitude,
    String rewardNote = '',
    bool ownerVerified = false,
    int capacity = 1,
    bool groupActivity = false,
    DateTime? eventStartsAt,
    bool repeatWeekly = false,
    String communityId = '',
    String communityName = '',
    String? visibility,
  }) {
    final now = DateTime.now();
    final req = RequestModel(
      id: 'r-${now.microsecondsSinceEpoch}-${_idSeq++}',
      ownerId: ownerId,
      ownerName: ownerName,
      ownerVerified: ownerVerified,
      title: title,
      description: description,
      offerCategory: offerCategory,
      subcategory: subcategory,
      kind: kind,
      locationLabel: locationLabel,
      countryCode: countryCode,
      city: city,
      latitude: approximateCoordinateOrNull(latitude),
      longitude: approximateCoordinateOrNull(longitude),
      rewardNote: rewardNote,
      createdAt: now,
      expiresAt: now.add(Duration(days: validDays)),
      capacity: capacity,
      groupActivity: groupActivity,
      eventStartsAt: groupActivity ? eventStartsAt : null,
      repeatWeekly: repeatWeekly,
      repeatDays: validDays,
      communityId: communityId,
      communityName: communityName,
      visibility: resolveListingVisibility(
          visibility: visibility, communityId: communityId),
      participants: [ownerId],
    );
    requests.insert(0, req);
    _persistRequests();
    _notify();
    return req;
  }

  void updateRequest(RequestModel request) {
    final i = requests.indexWhere((r) => r.id == request.id);
    if (i == -1) return;
    requests[i] = request;
    _persistRequests();
    _notify();
  }

  void deleteRequest(String id) {
    DeletedListings.mark(id);
    requests.removeWhere((r) => r.id == id);
    if (listingPhotos.remove(id) != null) {
      _prefs?.setString('demo_listing_photos', jsonEncode(listingPhotos));
    }
    applications.removeWhere((a) => a.requestId == id);
    messages.remove(id);
    final group = groupMessages.remove(id) ?? const <MessageModel>[];
    for (final m in group) {
      chatPhotos.remove(m.id);
      chatFiles.remove(m.id);
    }
    _saveString('demo_chat_photos', jsonEncode(chatPhotos));
    _saveString('demo_chat_files', jsonEncode(chatFiles));
    _persistRequests();
    _persistApplications();
    _persistMessages();
    _notify();
  }

  /// Listing photos by listing id: 1-4 base64 JPEGs, first = cover.
  final Map<String, List<String>> listingPhotos = {};

  /// Chat photo bytes by message id (demo mirror of chatPhotos).
  final Map<String, String> chatPhotos = {};

  void setChatPhoto(String messageId, String base64) {
    chatPhotos[messageId] = base64;
    _prefs?.setString('demo_chat_photos', jsonEncode(chatPhotos));
  }

  /// Chat file payloads by message id (demo mirror of chatFiles):
  /// {name, mime, data(base64)}.
  final Map<String, Map<String, dynamic>> chatFiles = {};

  void setChatFile(String messageId, String name, String mime, String base64) {
    chatFiles[messageId] = {'name': name, 'mime': mime, 'data': base64};
    _saveString('demo_chat_files', jsonEncode(chatFiles));
  }

  void setListingPhoto(String requestId, String? base64) {
    setListingPhotos(requestId, base64 == null ? const [] : [base64]);
  }

  void setListingPhotos(String requestId, List<String> base64s) {
    if (base64s.isEmpty) {
      listingPhotos.remove(requestId);
    } else {
      listingPhotos[requestId] = base64s.take(4).toList();
    }
    _prefs?.setString('demo_listing_photos', jsonEncode(listingPhotos));
    _notify();
  }

  void setParticipants(String id, List<String> participants) {
    final i = requests.indexWhere((r) => r.id == id);
    if (i == -1) return;
    requests[i] = requests[i].copyWith(participants: participants);
    _persistRequests();
    _notify();
  }

  void setRequestStatus(String id, String status) {
    final i = requests.indexWhere((r) => r.id == id);
    if (i == -1) return;
    requests[i] = requests[i].copyWith(status: status);
    _persistRequests();
    _notify();
  }

  void _seed() {
    final now = DateTime.now();
    RequestModel listing({
      required String id,
      required String owner,
      required String title,
      required String description,
      required String category,
      String subcategory = '',
      required String kind,
      required Place place,
      String reward = '',
      required int hoursAgo,
      required int validDays,
      int capacity = 1,
    }) {
      return RequestModel(
        id: id,
        ownerId: 'seed-$id',
        ownerName: owner,
        ownerVerified: false, // demo: no verified badges
        title: title,
        description: description,
        offerCategory: category,
        subcategory: subcategory,
        kind: kind,
        locationLabel: place.areaLabel,
        countryCode: place.countryCode,
        city: place.city,
        latitude: place.latitude,
        longitude: place.longitude,
        rewardNote: reward,
        capacity: capacity,
        createdAt: now.subtract(Duration(hours: hoursAgo)),
        expiresAt: now.add(Duration(days: validDays)),
      );
    }

    final eindhoven = placeById('nl-eindhoven')!;
    final amsterdam = placeById('nl-amsterdam')!;
    final utrecht = placeById('nl-utrecht')!;
    final istanbul = placeById('tr-istanbul')!;
    final berlin = placeById('de-berlin')!;

    requests.addAll([
      listing(
        id: 'demo-1',
        owner: 'Sanne V.',
        title: 'Help carrying a sofa upstairs',
        description:
            'Moving a two-seat sofa to the second floor on Saturday morning. Coffee and lunch are on me.',
        category: 'transport',
        subcategory: 'heavy_lifting',
        kind: 'request',
        place: eindhoven,
        reward: 'Lunch + homemade cake',
        hoursAgo: 2,
        validDays: 4,
      ),
      listing(
        id: 'demo-2',
        owner: 'Emre K.',
        title: 'Bisiklet tamiri yapabilirim',
        description:
            'Lastik, fren ve vites ayarı yapıyorum. Parçayı sen getir, işçilik benden. Hafta sonları müsaitim.',
        category: 'vehicle',
        subcategory: 'bike_repair',
        kind: 'offer',
        place: eindhoven,
        reward: 'Bir kahve yeterli',
        hoursAgo: 5,
        validDays: 14,
        // Unlimited offer demo: everyone interested can be
        // selected, the listing never fills.
        capacity: 0,
      ),
      listing(
        id: 'demo-3',
        owner: 'Lotte D.',
        title: 'Boodschappen voor mijn moeder',
        description:
            'Mijn moeder (78) heeft hulp nodig met de wekelijkse boodschappen op donderdagmiddag.',
        category: 'food',
        subcategory: 'grocery_shopping',
        kind: 'request',
        place: eindhoven,
        reward: 'Reiskosten worden vergoed',
        hoursAgo: 8,
        validDays: 7,
      ),
      listing(
        id: 'demo-4',
        owner: 'Fatma A.',
        title: 'Ev yemekleri paylaşıyorum',
        description:
            'Her cuma fazla pişiriyorum; bir porsiyon sıcak yemek isteyen komşulara ücretsiz verebilirim.',
        category: 'food',
        subcategory: 'home_cooking',
        kind: 'offer',
        place: eindhoven,
        hoursAgo: 12,
        validDays: 7,
      ),
      listing(
        id: 'demo-5',
        owner: 'Jonas B.',
        title: 'Dutch conversation practice',
        description:
            'I am learning Dutch (A2) and looking for a conversation partner for one hour a week. I can teach German in return.',
        category: 'education',
        subcategory: 'conversation_practice',
        kind: 'request',
        place: amsterdam,
        reward: 'German lessons in return',
        hoursAgo: 20,
        validDays: 14,
      ),
      listing(
        id: 'demo-6',
        owner: 'Meryem S.',
        title: 'Çocuklara matematik dersi',
        description:
            'İlkokul ve ortaokul öğrencilerine hafta içi akşamları matematik ve Türkçe desteği verebilirim.',
        category: 'education',
        subcategory: 'math',
        kind: 'offer',
        place: utrecht,
        hoursAgo: 26,
        validDays: 14,
      ),
      listing(
        id: 'demo-7',
        owner: 'Ayşe K.',
        title: 'Sıcak çorba ihtiyacım var',
        description:
            'Akşam yemeği için sıcak çorba yapabilecek biri arıyorum. Hastayım, dışarı çıkamıyorum.',
        category: 'food',
        subcategory: 'home_cooking',
        kind: 'request',
        place: istanbul,
        reward: 'Karşılığında ev yapımı kurabiye',
        hoursAgo: 30,
        validDays: 3,
      ),
      listing(
        id: 'demo-8',
        owner: 'Lukas H.',
        title: 'Hilfe beim Streichen angeboten',
        description:
            'Ich streiche gerne und habe am Wochenende Zeit für ein Zimmer. Farbe und Material bitte bereitstellen.',
        category: 'home_repair',
        subcategory: 'painting',
        kind: 'offer',
        place: berlin,
        reward: 'Ein gemeinsames Abendessen',
        hoursAgo: 40,
        validDays: 10,
      ),
    ]);
  }

  // ---- Communities ----
  CommunityModel addCommunity({
    required String ownerId,
    required String ownerName,
    required String name,
    required String areaLabel,
    required String description,
    String joinMode = 'approval',
  }) {
    final community = CommunityModel(
      id: 'c-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      areaLabel: areaLabel.trim(),
      description: description.trim(),
      ownerId: ownerId,
      ownerName: ownerName,
      memberIds: [ownerId],
      createdAt: DateTime.now(),
      joinMode: joinMode,
      inviteCode: generateInviteCode(),
    );
    communities.insert(0, community);
    _persistCommunities();
    _notify();
    return community;
  }

  void updateCommunity(CommunityModel community) {
    final i = communities.indexWhere((c) => c.id == community.id);
    if (i == -1) return;
    // Join/leave owns memberIds; edits never overwrite it, and the
    // invite code is managed separately.
    communities[i] = community.copyWith(
        memberIds: communities[i].memberIds,
        inviteCode: communities[i].inviteCode);
    _persistCommunities();
    _notify();
  }

  void deleteCommunity(String id) {
    // Detach tagged listings like the Firestore path: public
    // untag, community-only close.
    var detached = false;
    for (var i = 0; i < requests.length; i++) {
      if (requests[i].communityId == id) {
        requests[i] = detachListingFromCommunity(requests[i]);
        detached = true;
      }
    }
    if (detached) _persistRequests();
    communities.removeWhere((c) => c.id == id);
    announcements.remove(id);
    final msgs = communityMessages.remove(id) ?? const <MessageModel>[];
    for (final m in msgs) {
      chatPhotos.remove(m.id);
      chatFiles.remove(m.id);
    }
    _saveString('demo_chat_photos', jsonEncode(chatPhotos));
    _saveString('demo_chat_files', jsonEncode(chatFiles));
    joinRequests.remove(id);
    _persistCommunities();
    _persistAnnouncements();
    _persistMessages();
    _persistJoinRequests();
    _notify();
  }

  /// Demo mirror of ownership succession on owner account
  /// deletion: transfer to the longest-standing moderator/member
  /// (notifying the demo user when they are successor/member), or
  /// delete the community when the owner was alone in it.
  String handleOwnerAccountDeletion(String communityId, String ownerId,
      {String ownerName = ''}) {
    final i = communities.indexWhere((c) => c.id == communityId);
    if (i == -1 || communities[i].ownerId != ownerId) return '';
    final community = communities[i];
    final successor = communitySuccessor(community);
    if (successor == null) {
      deleteCommunity(communityId);
      return '';
    }
    var successorName = successor == demoUid ? profileName : '';
    if (successorName.isEmpty) {
      for (final r in requests) {
        if (r.ownerId == successor && r.ownerName.isNotEmpty) {
          successorName = r.ownerName;
          break;
        }
      }
    }
    if (successor == demoUid) {
      addTypedNotification(
        type: NotificationType.communityOwnershipTransferred,
        actorId: ownerId,
        actorName: ownerName,
        listingId: community.id,
        listingTitle: community.name,
        dedupeKey:
            '${NotificationType.communityOwnershipTransferred}_${community.id}_$ownerId',
      );
    }
    for (final member
        in ownershipNoticeRecipients(community, successorId: successor)) {
      if (member != demoUid) continue;
      addTypedNotification(
        type: NotificationType.communityOwnerChanged,
        actorId: ownerId,
        actorName: ownerName,
        listingId: community.id,
        listingTitle: community.name,
        dedupeKey:
            '${NotificationType.communityOwnerChanged}_${community.id}_$ownerId',
      );
    }
    communities[i] = transferCommunityOwnership(community,
        successorId: successor, successorName: successorName);
    _persistCommunities();
    _notify();
    return successor;
  }

  /// Demo mirror of the expiry sweep: flip an expired open
  /// listing to expired and notify the demo user once when it is
  /// theirs. Weekly-recurring listings are never swept.
  bool sweepExpiredListing(RequestModel listing,
      {required String actorId, required String actorName}) {
    final i = requests.indexWhere((r) => r.id == listing.id);
    if (i == -1 || !isSweepableExpired(requests[i], DateTime.now())) {
      return false;
    }
    requests[i] = requests[i].copyWith(status: 'expired');
    _persistRequests();
    if (requests[i].ownerId == demoUid) {
      addTypedNotification(
        type: NotificationType.listingExpired,
        actorId: actorId,
        actorName: actorName,
        listingId: listing.id,
        listingTitle: listing.title,
        dedupeKey: expiryNoticeKey(listing),
      );
    }
    _notify();
    return true;
  }

  CommunityModel? communityById(String id) {
    for (final c in communities) {
      if (c.id == id) return c;
    }
    return null;
  }

  void joinCommunity(String communityId, String uid) {
    final i = communities.indexWhere((c) => c.id == communityId);
    if (i == -1 || communities[i].memberIds.contains(uid)) return;
    // Approval communities join via requestJoinCommunity/approve,
    // mirroring the rules (direct join is denied there).
    if (communities[i].isApproval) return;
    communities[i] =
        communities[i].copyWith(memberIds: [...communities[i].memberIds, uid]);
    _persistCommunities();
    _notify();
  }

  List<CommunityJoinRequest> joinRequestsOf(String communityId) {
    final list =
        List<CommunityJoinRequest>.from(joinRequests[communityId] ?? const []);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void _notifyCommunity({
    required String recipientId,
    required String type,
    required String actorId,
    required String actorName,
    required CommunityModel community,
  }) {
    if (recipientId != demoUid) return;
    addTypedNotification(
      type: type,
      actorId: actorId,
      actorName: actorName,
      listingId: community.id,
      listingTitle: community.name,
      dedupeKey: '${type}_${community.id}_${actorId}_'
          '${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// Demo mirror of the join flow: open or valid invite code joins
  /// immediately (true); approval leaves a pending request and
  /// notifies the leaders (false). Wrong code throws.
  bool requestJoinCommunity({
    required String communityId,
    required String uid,
    required String name,
    String inviteCode = '',
  }) {
    final i = communities.indexWhere((c) => c.id == communityId);
    if (i == -1) throw StateError('community-not-found');
    final community = communities[i];
    if (community.isMember(uid)) return true;
    final code = normalizeInviteCode(inviteCode);
    if (code.isNotEmpty) {
      if (community.inviteCode.isEmpty ||
          normalizeInviteCode(community.inviteCode) != code) {
        throw StateError('invalid-invite-code');
      }
      communities[i] =
          community.copyWith(memberIds: [...community.memberIds, uid]);
      joinRequests[communityId]?.removeWhere((r) => r.uid == uid);
      _persistCommunities();
      _persistJoinRequests();
      _notify();
      return true;
    }
    if (!community.isApproval) {
      communities[i] =
          community.copyWith(memberIds: [...community.memberIds, uid]);
      _persistCommunities();
      _notify();
      return true;
    }
    final list = joinRequests.putIfAbsent(communityId, () => []);
    final existing = list.indexWhere((r) => r.uid == uid);
    if (existing != -1 && list[existing].isPending) return false;
    if (existing != -1) list.removeAt(existing);
    list.add(
        CommunityJoinRequest(uid: uid, name: name, createdAt: DateTime.now()));
    _persistJoinRequests();
    for (final leader in {community.ownerId, ...community.moderatorIds}) {
      _notifyCommunity(
        recipientId: leader,
        type: NotificationType.communityJoinRequest,
        actorId: uid,
        actorName: name,
        community: community,
      );
    }
    _notify();
    return false;
  }

  void approveJoinRequest(String communityId, String requesterId,
      {required String actorId, String actorName = ''}) {
    final i = communities.indexWhere((c) => c.id == communityId);
    if (i == -1) return;
    final community = communities[i];
    if (!community.isMember(requesterId)) {
      communities[i] =
          community.copyWith(memberIds: [...community.memberIds, requesterId]);
    }
    joinRequests[communityId]?.removeWhere((r) => r.uid == requesterId);
    _persistCommunities();
    _persistJoinRequests();
    _notifyCommunity(
      recipientId: requesterId,
      type: NotificationType.communityJoinApproved,
      actorId: actorId,
      actorName: actorName,
      community: community,
    );
    _notify();
  }

  void rejectJoinRequest(String communityId, String requesterId,
      {required String actorId, String actorName = ''}) {
    final community = communityById(communityId);
    final list = joinRequests[communityId];
    if (community == null || list == null) return;
    final i = list.indexWhere((r) => r.uid == requesterId);
    if (i == -1) return;
    list[i] = CommunityJoinRequest(
        uid: requesterId,
        name: list[i].name,
        status: 'rejected',
        createdAt: list[i].createdAt);
    _persistJoinRequests();
    _notifyCommunity(
      recipientId: requesterId,
      type: NotificationType.communityJoinRejected,
      actorId: actorId,
      actorName: actorName,
      community: community,
    );
    _notify();
  }

  void cancelJoinRequest(String communityId, String uid) {
    joinRequests[communityId]?.removeWhere((r) => r.uid == uid);
    _persistJoinRequests();
    _notify();
  }

  String inviteCodeOf(String communityId) =>
      communityById(communityId)?.inviteCode ?? '';

  String regenerateInviteCode(String communityId) {
    final code = generateInviteCode();
    setInviteCode(communityId, code);
    return code;
  }

  void setInviteCode(String communityId, String code) {
    final i = communities.indexWhere((c) => c.id == communityId);
    if (i == -1) return;
    communities[i] = communities[i].copyWith(inviteCode: code);
    _persistCommunities();
    _notify();
  }

  void leaveCommunity(String communityId, String uid) {
    final i = communities.indexWhere((c) => c.id == communityId);
    // The owner cannot leave their own community (delete instead),
    // mirroring the Firestore rules.
    if (i == -1 || communities[i].ownerId == uid) return;
    communities[i] = communities[i].copyWith(
        memberIds: communities[i].memberIds.where((m) => m != uid).toList(),
        moderatorIds:
            communities[i].moderatorIds.where((m) => m != uid).toList());
    joinRequests[communityId]?.removeWhere((r) => r.uid == uid);
    detachMemberListings(communityId, uid);
    _persistCommunities();
    _persistJoinRequests();
    _notify();
  }

  /// Mirror of the Firestore detach: the departing member's
  /// listings leave the community feed (public untagged,
  /// community-only closed). Returns how many were affected.
  int detachMemberListings(String communityId, String uid) {
    var affected = 0;
    for (var i = 0; i < requests.length; i++) {
      final r = requests[i];
      if (r.communityId == communityId && r.ownerId == uid) {
        requests[i] = detachListingFromCommunity(r);
        affected++;
      }
    }
    if (affected > 0) _persistRequests();
    return affected;
  }

  void removeCommunityMember(String communityId, String uid,
      {String actorId = '', String actorName = ''}) {
    final i = communities.indexWhere((c) => c.id == communityId);
    if (i == -1 || communities[i].ownerId == uid) return;
    communities[i] = communities[i].copyWith(
        memberIds: communities[i].memberIds.where((m) => m != uid).toList(),
        moderatorIds:
            communities[i].moderatorIds.where((m) => m != uid).toList());
    joinRequests[communityId]?.removeWhere((r) => r.uid == uid);
    final affected = detachMemberListings(communityId, uid);
    if (affected > 0 && uid == demoUid) {
      addTypedNotification(
        type: NotificationType.communityListingRemoved,
        actorId: actorId,
        actorName: actorName,
        listingId: communityId,
        listingTitle: communities[i].name,
      );
    }
    _persistCommunities();
    _persistJoinRequests();
    _notify();
  }

  List<CommunityAnnouncement> announcementsOf(String communityId) {
    final list = List<CommunityAnnouncement>.from(
        announcements[communityId] ?? const []);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void addAnnouncement({
    required String communityId,
    required String authorId,
    required String authorName,
    required String title,
    required String body,
  }) {
    announcements.putIfAbsent(communityId, () => []).insert(
          0,
          CommunityAnnouncement(
            id: 'ann-${DateTime.now().microsecondsSinceEpoch}',
            communityId: communityId,
            authorId: authorId,
            authorName: authorName,
            title: title.trim(),
            body: body.trim(),
            createdAt: DateTime.now(),
          ),
        );
    _persistAnnouncements();
    _notify();
  }

  void deleteAnnouncement(String communityId, String announcementId) {
    announcements[communityId]?.removeWhere((a) => a.id == announcementId);
    _persistAnnouncements();
    _notify();
  }

  // ---- Applications / Connections ----
  bool applyToRequest({
    required String requestId,
    required String ownerId,
    required String applicantId,
    bool waitlist = false,
    String intro = '',
  }) {
    // Community-only listings accept interest from members only
    // (rules enforce the same server-side).
    for (final r in requests.where((r) => r.id == requestId)) {
      if (r.isCommunityOnly &&
          applicantId != r.ownerId &&
          !(communityById(r.communityId)?.isMember(applicantId) ?? false)) {
        return false;
      }
    }
    final existingIdx = applications.indexWhere(
        (a) => a.requestId == requestId && a.applicantId == applicantId);
    if (existingIdx != -1) {
      final s = applications[existingIdx].status;
      if (s == 'withdrawn' ||
          s == 'rejected' ||
          s == 'not_selected' ||
          s == 'removed') {
        applications[existingIdx] = applications[existingIdx]
            .copyWith(status: waitlist ? 'waitlisted' : 'pending');
        _persistApplications();
        _notify();
        if (!waitlist) {
          _simulateDemoAnswer(applications[existingIdx].id, ownerId);
        }
        return true;
      }
      return false;
    }
    final appId = 'a-${DateTime.now().millisecondsSinceEpoch}';
    applications.insert(
      0,
      ApplicationModel(
        id: appId,
        requestId: requestId,
        ownerId: ownerId,
        applicantId: applicantId,
        status: waitlist ? 'waitlisted' : 'pending',
        intro: intro.trim(),
      ),
    );
    _persistApplications();
    _notify();
    if (!waitlist) _simulateDemoAnswer(appId, ownerId);
    return true;
  }

  /// Demo simulation: the (fictional) owner answers interest after
  /// a short delay — status moves to chatting and a greeting lands
  /// in the 1:1 thread, so demo users see the real flow instead of
  /// interest that is never answered. No-op if the user withdrew
  /// meanwhile or the application is no longer pending.
  void _simulateDemoAnswer(String appId, String ownerId) {
    Future<void>.delayed(const Duration(seconds: 4), () {
      final i = applications.indexWhere((a) => a.id == appId);
      if (i == -1 || applications[i].status != 'pending') return;
      applications[i] = applications[i].copyWith(status: 'chatting');
      final thread = messages.putIfAbsent(appId, () => []);
      if (thread.isEmpty) {
        thread.add(MessageModel(
          id: 'm-${DateTime.now().microsecondsSinceEpoch}',
          applicationId: appId,
          senderId: ownerId,
          text: 'Hi! Thanks for your interest — happy to talk through '
              'the details here. (Demo reply)',
        ));
      }
      _persistApplications();
      _persistMessages();
      addTypedNotification(
        type: NotificationType.chatStarted,
        actorId: ownerId,
        actorName: '',
        listingId: applications[i].requestId,
        listingTitle: requests
                .where((r) => r.id == applications[i].requestId)
                .map((r) => r.title)
                .firstOrNull ??
            '',
        applicationId: appId,
        dedupeKey: 'demo_answer_$appId',
      );
      _notify();
    });
  }

  void setApplicationStatus(String id, String status) {
    final i = applications.indexWhere((a) => a.id == id);
    if (i == -1) return;
    // Mirror the Firestore selection transaction: selecting into a
    // full listing fails instead of overfilling participants.
    if (status == 'active') {
      final app = applications[i];
      final ri = requests.indexWhere((r) => r.id == app.requestId);
      if (ri != -1 &&
          !canSelectInto(
            participants: requests[ri].participants,
            ownerId: requests[ri].ownerId,
            capacity: requests[ri].capacity,
            applicantId: app.applicantId,
          )) {
        throw const CapacityFullException();
      }
    }
    applications[i] = applications[i].copyWith(status: status);
    // Keep the listing's participants in sync, like the Firestore
    // repository's arrayUnion/arrayRemove on accept/remove.
    final app = applications[i];
    final ri = requests.indexWhere((r) => r.id == app.requestId);
    if (ri != -1) {
      final parts = List<String>.from(requests[ri].participants);
      if (status == 'active' && !parts.contains(app.applicantId)) {
        parts.add(app.applicantId);
      }
      if (status == 'removed' ||
          status == 'rejected' ||
          status == 'withdrawn') {
        parts.remove(app.applicantId);
      }
      requests[ri] = requests[ri].copyWith(
        participants: parts,
        status: status == 'completed' && requests[ri].capacity == 1
            ? 'completed'
            : requests[ri].status,
      );
      _persistRequests();
    }
    _persistApplications();
    _notify();
  }

  // ---- Completed-chat archive / reopen ----
  void _updateApplication(
      String id, ApplicationModel Function(ApplicationModel) update) {
    final i = applications.indexWhere((a) => a.id == id);
    if (i == -1) return;
    applications[i] = update(applications[i]);
    _persistApplications();
    _notify();
  }

  void requestChatReopen(String id, String uid) {
    _updateApplication(
        id,
        (a) => a.copyWith(
              chatReopenState: 'requested',
              chatReopenRequestedBy: uid,
              chatReopenRequestedAt: DateTime.now(),
              archiveHiddenFor:
                  a.archiveHiddenFor.where((u) => u != uid).toList(),
            ));
    // Demo partner accepts shortly after, so the reopened chat
    // is reachable without a second account.
    Timer(const Duration(seconds: 3), () {
      final i = applications.indexWhere((a) => a.id == id);
      if (i == -1 || applications[i].chatReopenState != 'requested') return;
      respondChatReopen(
          id,
          applications[i].ownerId == uid
              ? applications[i].applicantId
              : applications[i].ownerId,
          accept: true);
    });
  }

  void respondChatReopen(String id, String uid, {required bool accept}) {
    _updateApplication(
        id,
        (a) => a.copyWith(
              chatReopenState: accept ? 'open' : 'declined',
              archiveHiddenFor: accept
                  ? a.archiveHiddenFor
                      .where((u) => u != uid && u != a.chatReopenRequestedBy)
                      .toList()
                  : a.archiveHiddenFor,
            ));
  }

  void hideChatArchive(String id, String uid) {
    _updateApplication(
        id,
        (a) => a.copyWith(
            archiveHiddenFor: {...a.archiveHiddenFor, uid}.toList()));
  }

  // ---- Messages ----
  /// Messages are keyed by application id (one thread per connection).
  List<MessageModel> groupMessagesOf(String requestId) =>
      List<MessageModel>.from(groupMessages[requestId] ?? const []);

  MessageModel addGroupMessage(String requestId,
      {required String senderId,
      required String senderName,
      required String text,
      String kind = 'text',
      String fileName = '',
      int fileSize = 0,
      String fileMime = ''}) {
    final msg = MessageModel(
      id: 'gm-${DateTime.now().microsecondsSinceEpoch}',
      applicationId: requestId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      kind: kind,
      fileName: fileName,
      fileSize: fileSize,
      fileMime: fileMime,
    );
    groupMessages.putIfAbsent(requestId, () => []).add(msg);
    _persistMessages();
    _notify();
    return msg;
  }

  List<MessageModel> communityMessagesOf(String communityId) =>
      List<MessageModel>.from(communityMessages[communityId] ?? const []);

  MessageModel addCommunityMessage(String communityId,
      {required String senderId,
      required String senderName,
      required String text,
      String kind = 'text',
      String fileName = '',
      int fileSize = 0,
      String fileMime = '',
      bool pinned = false}) {
    final msg = MessageModel(
      id: 'cm-${DateTime.now().microsecondsSinceEpoch}',
      applicationId: communityId,
      senderId: senderId,
      senderName: senderName,
      text: text,
      kind: kind,
      fileName: fileName,
      fileSize: fileSize,
      fileMime: fileMime,
      pinned: pinned,
    );
    communityMessages.putIfAbsent(communityId, () => []).add(msg);
    _persistMessages();
    _notify();
    return msg;
  }

  void setCommunityMessagePinned(
      String communityId, String messageId, bool pinned) {
    final list = communityMessages[communityId];
    if (list == null) return;
    final i = list.indexWhere((m) => m.id == messageId);
    if (i == -1) return;
    list[i] = list[i].copyWith(pinned: pinned);
    _persistMessages();
    _notify();
  }

  void deleteCommunityMessage(String communityId, String messageId) {
    communityMessages[communityId]?.removeWhere((m) => m.id == messageId);
    chatPhotos.remove(messageId);
    chatFiles.remove(messageId);
    _saveString('demo_chat_photos', jsonEncode(chatPhotos));
    _saveString('demo_chat_files', jsonEncode(chatFiles));
    _persistMessages();
    _notify();
  }

  List<MessageModel> messagesOf(String applicationId) =>
      List<MessageModel>.from(messages[applicationId] ?? const []);

  MessageModel addMessage(
    String applicationId, {
    required String senderId,
    required String text,
    String kind = 'text',
    String fileName = '',
    int fileSize = 0,
    String fileMime = '',
  }) {
    final msg = MessageModel(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      applicationId: applicationId,
      senderId: senderId,
      text: text,
      kind: kind,
      fileName: fileName,
      fileSize: fileSize,
      fileMime: fileMime,
    );
    messages.putIfAbsent(applicationId, () => []).add(msg);
    _persistMessages();
    _notify();
    return msg;
  }

  // ---- Notifications ----
  void addNotification(String title, String body) {
    notifications.insert(
      0,
      AppNotification(
        id: 'n-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
      ),
    );
    _persistNotifications();
    _notify();
  }

  void addTypedNotification({
    required String type,
    required String actorId,
    String actorName = '',
    String listingId = '',
    String listingTitle = '',
    String applicationId = '',
    int stars = 0,
    String? dedupeKey,
  }) {
    if (dedupeKey != null && notifications.any((n) => n.id == dedupeKey)) {
      // Lifecycle events replace the old notice with a fresh
      // unread one (re-interest, re-selection); throttled types
      // keep the first. listing_closed is deliberately not fresh:
      // its explicit expiry dedupe key means "exactly once", and
      // refreshing it would re-notify on every app open.
      const freshTypes = {
        'application_received',
        'application_accepted',
        'application_rejected',
        'chat_started',
        'not_selected',
        'spot_opened',
        'participant_removed',
        'applicant_withdrawn',
        'event_no_show',
        'community_join_request',
        'community_join_approved',
        'community_join_rejected',
      };
      if (!freshTypes.contains(type) && !dedupeKey.startsWith('demo_')) {
        return;
      }
      notifications.removeWhere((n) => n.id == dedupeKey);
    }
    notifications.insert(
      0,
      AppNotification(
        id: dedupeKey ?? 'n-${DateTime.now().microsecondsSinceEpoch}',
        type: type,
        actorId: actorId,
        actorName: actorName,
        listingId: listingId,
        listingTitle: listingTitle,
        applicationId: applicationId,
        stars: stars,
      ),
    );
    _persistNotifications();
    _notify();
  }

  void removeNotification(String id) {
    notifications.removeWhere((n) => n.id == id);
    _persistNotifications();
    _notify();
  }

  void clearReadNotifications() {
    notifications.removeWhere((n) => n.read);
    _persistNotifications();
    _notify();
  }

  int get unreadNotifications => notifications.where((n) => !n.read).length;

  void markNotificationRead(String id) {
    for (var i = 0; i < notifications.length; i++) {
      if (notifications[i].id == id && !notifications[i].read) {
        notifications[i] = notifications[i].copyWith(read: true);
        _persistNotifications();
        _notify();
        return;
      }
    }
  }

  void markNotificationsRead() {
    for (var i = 0; i < notifications.length; i++) {
      notifications[i] = notifications[i].copyWith(read: true);
    }
    _persistNotifications();
    _notify();
  }

  // ---- Ratings / Rewards ----
  void addRating({
    String applicationId = '',
    required String requestId,
    required String fromUid,
    required String toUid,
    required int stars,
    String comment = '',
  }) {
    // One rating per connection per rater, mirroring Firestore rules.
    final exists = ratings.any((r) =>
        r.applicationId == applicationId &&
        r.fromUid == fromUid &&
        applicationId.isNotEmpty);
    if (exists || fromUid == toUid) return;
    ratings.add(
      RewardModel(
        id: applicationId.isEmpty
            ? 'rw-${DateTime.now().microsecondsSinceEpoch}'
            : '${applicationId}_$fromUid',
        applicationId: applicationId,
        requestId: requestId,
        fromUid: fromUid,
        toUid: toUid,
        stars: stars.clamp(1, 5),
        comment: comment,
      ),
    );
    _persistRatings();
    _notify();
  }

  Future<void> clearAll() async {
    requests.clear();
    communities.clear();
    announcements.clear();
    communityMessages.clear();
    joinRequests.clear();
    applications.clear();
    messages.clear();
    notifications.clear();
    ratings.clear();
    blockedUsers.clear();
    reports.clear();
    bannedUsers.clear();
    favorites.clear();
    readState.clear();
    savedSearches.clear();
    presence.clear();
    listingPhotos.clear();
    chatPhotos.clear();
    chatFiles.clear();
    groupMessages.clear();
    _blockOwnerUid = '';
    profileName = 'Demo Kullanıcı';
    profileEmail = 'demo@elver.app';
    profileLocation = 'Eindhoven';
    profileCountryCode = 'NL';
    profileCity = 'Eindhoven';
    profileLatitude = 51.44;
    profileLongitude = 5.48;
    profileSkills = ['bike_repair', 'math', 'home_cooking'];
    profileLanguages = ['tr', 'en'];
    onboardingSeen = false;
    demoMode = false;
    await _prefs?.clear();
    _prefs?.setInt('demo_schema', _schemaVersion);
    _seed();
    _seedDemoConnections();
    _persistRequests();
    _persistProfile();
    _notify();
  }

  double ratingFor(String uid) {
    final list = ratings.where((r) => r.toUid == uid).toList();
    if (list.isEmpty) return 0;
    final total = list.fold<int>(0, (sum, r) => sum + r.stars);
    return total / list.length;
  }
}
