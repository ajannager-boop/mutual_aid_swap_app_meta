import 'dart:async';
import 'dart:convert';

import 'demo_photo.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../categories.dart';
import '../geo.dart';
import '../models/application_model.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/request_model.dart';
import '../models/reward_model.dart';
import '../models/user_model.dart';
import '../places.dart';

export '../models/notification_model.dart';

/// Demo modu + yerel kalıcılık deposu. Tüm veriler SharedPreferences'ta saklanır.
class DemoStore {
  DemoStore._();
  static final DemoStore instance = DemoStore._();

  static const String demoUid = 'demo-user';
  static const int _schemaVersion = 3;

  SharedPreferences? _prefs;

  bool onboardingSeen = false;
  bool demoMode = false;
  String themeMode = 'light';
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
  final List<ApplicationModel> applications = [];
  final Map<String, List<MessageModel>> messages = {};
  final Map<String, List<MessageModel>> groupMessages = {};
  final List<AppNotification> notifications = [];
  final List<RewardModel> ratings = [];

  /// Blocked user id -> display name (local mirror for feed filtering).
  final Map<String, String> blockedUsers = {};
  final List<Map<String, dynamic>> reports = [];

  /// Moderation bans (demo mirror of Firestore banned/{uid}).
  final Map<String, String> bannedUsers = {};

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
  Stream<void> get changes => _changes.stream;

  void _notify() {
    _changes.add(null);
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    onboardingSeen = _prefs!.getBool('onboarding_seen') ?? false;
    demoMode = _prefs!.getBool('demo_mode') ?? false;
    themeMode = _prefs!.getString('theme_mode') ?? 'light';
    translateMessages = _prefs!.getBool('translate_messages') ?? true;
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
        profileLatitude =
            (map['latitude'] is num) ? (map['latitude'] as num).toDouble() : null;
        profileLongitude =
            (map['longitude'] is num) ? (map['longitude'] as num).toDouble() : null;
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
    _loadList('demo_applications', ApplicationModel.fromJson, applications);
    _loadList('demo_notifications',
        (m, {id}) => AppNotification.fromJson(m), notifications);
    _loadList('demo_ratings', RewardModel.fromJson, ratings);
    final blockedRaw = _prefs!.getString('blocked_users');
    final photosRaw = _prefs!.getString('demo_listing_photos');
    if (photosRaw != null) {
      try {
        (jsonDecode(photosRaw) as Map<String, dynamic>).forEach((k, v) {
          listingPhotos[k] = v.toString();
        });
      } catch (_) {}
    }
    if (blockedRaw != null) {
      try {
        (jsonDecode(blockedRaw) as Map<String, dynamic>)
            .forEach((k, v) => blockedUsers[k] = v.toString());
      } catch (_) {}
    }
    final bannedRaw = _prefs!.getString('banned_users');
    if (bannedRaw != null) {
      try {
        (jsonDecode(bannedRaw) as Map<String, dynamic>)
            .forEach((k, v) => bannedUsers[k] = v.toString());
      } catch (_) {}
    }
    final reportsRaw = _prefs!.getString('demo_reports');
    if (reportsRaw != null) {
      try {
        reports.addAll((jsonDecode(reportsRaw) as List<dynamic>)
            .map((e) => Map<String, dynamic>.from(e as Map)));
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
    final msgRaw = _prefs!.getString('demo_messages');
    if (msgRaw != null) {
      try {
        final map = jsonDecode(msgRaw) as Map<String, dynamic>;
        map.forEach((k, v) {
          messages[k] = (v as List<dynamic>)
              .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      } catch (_) {}
    }

    // Eski (bozuk karakterli) demo verilerini bir kez yenile.
    final schema = _prefs!.getInt('demo_schema') ?? 1;
    if (schema < _schemaVersion) {
      requests.clear();
      messages.clear();
      notifications.clear();
      _seed();
      _persistRequests();
      _persistMessages();
      _persistNotifications();
      _prefs!.setInt('demo_schema', _schemaVersion);
    } else if (requests.isEmpty) {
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
        requests[i] = r.copyWith(ownerVerified: true);
        patchedSeed = true;
      }
    }
    if (patchedSeed) _persistRequests();
    _seedDemoConnections();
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
        requests[i] = requests[i]
            .copyWith(offerCategory: seed.$1, subcategory: seed.$2);
        migrated = true;
      }
    }
    if (migrated) _persistRequests();
    // Demo photo for the sofa listing (also for persisted installs).
    listingPhotos.putIfAbsent('demo-1', () => demoSofaPhotoBase64);
    final pi = requests.indexWhere((r) => r.id == 'demo-1');
    if (pi != -1 && !requests[pi].hasPhoto) {
      requests[pi] = requests[pi].copyWith(hasPhoto: true);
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
        locationLabel: eindhoven.city,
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
        ownerVerified: true,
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
        eventAt: now.add(const Duration(days: 2, hours: 3)),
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
    messages.putIfAbsent('demo-app-chatting', () => [
          MessageModel(
            id: 'demo-msg-chat-1',
            applicationId: 'demo-app-chatting',
            senderId: 'seed-demo-5',
            senderName: 'Jonas B.',
            text: 'Hi! How high are the gutters, roughly?',
            createdAt: now.subtract(const Duration(minutes: 35)),
          ),
        ]);
    groupMessages.putIfAbsent('demo-group', () => [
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
        ownerVerified: true,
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
        eventAt: now.subtract(const Duration(days: 1)),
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
        rsvp: 'yes',
        createdAt: now.subtract(const Duration(days: 2)),
      ));
    }
    groupMessages.putIfAbsent('demo-group-done', () => [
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
        eventAt: now.subtract(const Duration(hours: 3)),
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
        rsvp: 'yes',
        createdAt: now.subtract(const Duration(hours: 20)),
      ));
    }
    groupMessages.putIfAbsent('demo-own-group', () => [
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
    final oi = requests.indexWhere((r) => r.id == 'demo-own-group');
    if (oi != -1 && !requests[oi].repeatWeekly) {
      requests[oi] = requests[oi].copyWith(repeatWeekly: true);
      _persistRequests();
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
      final list = jsonDecode(raw) as List<dynamic>;
      target
        ..clear()
        ..addAll(list.map((e) => fromJson(e as Map<String, dynamic>)));
    } catch (_) {}
  }

  void _saveString(String key, String value) {
    _prefs?.setString(key, value);
  }

  void _persistRequests() => _saveString(
      'demo_requests', jsonEncode(requests.map((r) => r.toJson()).toList()));

  void _persistApplications() => _saveString('demo_applications',
      jsonEncode(applications.map((a) => a.toJson()).toList()));

  void _persistMessages() => _saveString(
      'demo_messages',
      jsonEncode(messages.map(
          (k, v) => MapEntry(k, v.map((m) => m.toJson()).toList()))));

  void _persistNotifications() => _saveString('demo_notifications',
      jsonEncode(notifications.map((n) => n.toJson()).toList()));

  void _persistRatings() => _saveString(
      'demo_ratings', jsonEncode(ratings.map((r) => r.toJson()).toList()));

  // ---- Safety: blocks + reports ----
  bool isBlocked(String userId) => blockedUsers.containsKey(userId);

  void blockUser(String userId, String name) {
    blockedUsers[userId] = name;
    _saveString('blocked_users', jsonEncode(blockedUsers));
    _notify();
  }

  void unblockUser(String userId) {
    blockedUsers.remove(userId);
    _saveString('blocked_users', jsonEncode(blockedUsers));
    _notify();
  }

  void addReport({
    required String listingId,
    required String ownerId,
    required String reason,
  }) {
    reports.add({
      'id': 'report-${DateTime.now().microsecondsSinceEpoch}',
      'listingId': listingId,
      'ownerId': ownerId,
      'reporterId': demoUid,
      'reason': reason,
      'status': 'open',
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

  // ---- Flags ----
  void setOnboardingSeen() {
    onboardingSeen = true;
    _prefs?.setBool('onboarding_seen', true);
  }

  void setDemoMode(bool value) {
    demoMode = value;
    _prefs?.setBool('demo_mode', value);
  }

  void setThemeMode(String value) {
    themeMode = value;
    _prefs?.setString('theme_mode', value);
  }

  void setTranslateMessages(bool value) {
    translateMessages = value;
    _prefs?.setBool('translate_messages', value);
  }

  void setLanguageCode(String value) {
    languageCode = value;
    _prefs?.setString('language_code', value);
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
    _persistProfile();
    _notify();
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
    DateTime? eventAt,
    bool repeatWeekly = false,
  }) {
    final now = DateTime.now();
    final req = RequestModel(
      id: 'r-${now.millisecondsSinceEpoch}',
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
      eventAt: eventAt,
      repeatWeekly: repeatWeekly,
      repeatDays: validDays,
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
    requests.removeWhere((r) => r.id == id);
    applications.removeWhere((a) => a.requestId == id);
    messages.remove(id);
    _persistRequests();
    _persistApplications();
    _persistMessages();
    _notify();
  }

  final Map<String, String> listingPhotos = {};

  void setListingPhoto(String requestId, String? base64) {
    if (base64 == null) {
      listingPhotos.remove(requestId);
    } else {
      listingPhotos[requestId] = base64;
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
    }) {
      return RequestModel(
        id: id,
        ownerId: 'seed-$id',
        ownerName: owner,
        ownerVerified: id != 'demo-3' && id != 'demo-7',
        title: title,
        description: description,
        offerCategory: category,
        subcategory: subcategory,
        kind: kind,
        locationLabel: place.city,
        countryCode: place.countryCode,
        city: place.city,
        latitude: place.latitude,
        longitude: place.longitude,
        rewardNote: reward,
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

  // ---- Applications / Connections ----
  void applyToRequest({
    required String requestId,
    required String ownerId,
    required String applicantId,
    bool waitlist = false,
    String intro = '',
  }) {
    final existingIdx = applications.indexWhere(
        (a) => a.requestId == requestId && a.applicantId == applicantId);
    if (existingIdx != -1) {
      final s = applications[existingIdx].status;
      if (s == 'withdrawn' || s == 'rejected' || s == 'not_selected') {
        applications[existingIdx] = applications[existingIdx]
            .copyWith(status: waitlist ? 'waitlisted' : 'pending');
        _persistApplications();
        _notify();
      }
      return;
    }
    applications.insert(
      0,
      ApplicationModel(
        id: 'a-${DateTime.now().millisecondsSinceEpoch}',
        requestId: requestId,
        ownerId: ownerId,
        applicantId: applicantId,
        status: waitlist ? 'waitlisted' : 'pending',
        intro: intro.trim(),
      ),
    );
    // Karşı tarafın ilk selamı (demo simülasyonu)
    messages.putIfAbsent(requestId, () => []);
    if (messages[requestId]!.isEmpty) {
      messages[requestId]!.add(
        MessageModel(
          id: 'm-${DateTime.now().microsecondsSinceEpoch}',
          senderId: ownerId,
          text: 'Merhaba! İsteğinizle ilgilenebilirim, detayları konuşabiliriz. 👋',
        ),
      );
    }
    _persistApplications();
    _persistMessages();
    _notify();
  }

  void setApplicationStatus(String id, String status) {
    final i = applications.indexWhere((a) => a.id == id);
    if (i == -1) return;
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
      if (status == 'removed' || status == 'rejected' || status == 'withdrawn') {
        parts.remove(app.applicantId);
      }
      requests[ri] = requests[ri].copyWith(participants: parts);
      _persistRequests();
    }
    _persistApplications();
    _notify();
  }

  void setApplicationRsvp(String id, String rsvp) {
    final i = applications.indexWhere((a) => a.id == id);
    if (i == -1) return;
    applications[i] = applications[i].copyWith(rsvp: rsvp);
    _persistApplications();
    _notify();
  }

  // ---- Messages ----
  /// Messages are keyed by application id (one thread per connection).
  List<MessageModel> groupMessagesOf(String requestId) =>
      List<MessageModel>.from(groupMessages[requestId] ?? const []);

  void addGroupMessage(String requestId,
      {required String senderId,
      required String senderName,
      required String text}) {
    groupMessages.putIfAbsent(requestId, () => []).add(MessageModel(
          id: 'gm-${DateTime.now().millisecondsSinceEpoch}',
          applicationId: requestId,
          senderId: senderId,
          senderName: senderName,
          text: text,
        ));
    _notify();
  }

  List<MessageModel> messagesOf(String applicationId) =>
      List<MessageModel>.from(messages[applicationId] ?? const []);

  MessageModel addMessage(
    String applicationId, {
    required String senderId,
    required String text,
  }) {
    final msg = MessageModel(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      applicationId: applicationId,
      senderId: senderId,
      text: text,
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
      return;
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

  int get unreadNotifications => notifications.where((n) => !n.read).length;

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
    applications.clear();
    messages.clear();
    notifications.clear();
    ratings.clear();
    blockedUsers.clear();
    reports.clear();
    bannedUsers.clear();
    favorites.clear();
    readState.clear();
    listingPhotos.clear();
    profileName = 'Demo Kullanıcı';
    profileEmail = 'demo@paylas.app';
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