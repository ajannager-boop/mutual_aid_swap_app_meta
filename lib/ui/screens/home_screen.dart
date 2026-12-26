import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/deep_link.dart';
import '../../core/demo/demo_store.dart';
import '../../core/listing_discovery.dart';
import '../../core/geo.dart';
import '../../core/local_notifications.dart';
import '../../core/models/application_model.dart';
import '../../core/models/request_model.dart';
import '../../core/models/user_model.dart';
import '../../core/application_flow.dart';
import '../../core/connections_logic.dart';
import '../../core/models/message_model.dart';
import '../../core/providers.dart';
import '../../core/rate_limiter.dart';
import '../../core/repositories/safety_repository.dart';
import '../../core/taxonomy.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/app_logo.dart';
import '../widgets/category_style.dart';
import '../widgets/decorative_pattern.dart';
import '../widgets/map_view.dart';
import '../widgets/request_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/translatable_text.dart';
import '../widgets/shimmer_card.dart';
import 'chat_screen.dart';
import 'group_chat_screen.dart';
import 'login_screen.dart';
import 'my_requests_screen.dart';
import 'notifications_screen.dart';
import 'public_profile_screen.dart';
import 'profile_edit_screen.dart';
import 'request_detail_screen.dart';
import 'request_form.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final List<RequestModel> _allRequests = [];
  final List<ApplicationModel> _applications = [];
  StreamSubscription<List<RequestModel>>? _reqSub;
  StreamSubscription<List<ApplicationModel>>? _appSub;
  // Stream failures with nothing loaded yet surface as an
  // error state with retry instead of a misleading empty feed.
  bool _feedError = false;
  bool _appsError = false;
  late final StreamSubscription<void> _storeSub;
  late final StreamSubscription<List<AppNotification>> _notifSub;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  final _feedScroll = ScrollController();
  // Incremental feed reveal: render the first page of cards, then
  // grow on scroll / "show more" instead of building every card
  // (and firing every photo load) up front.
  static const _feedPageSize = 30;
  int _visibleCount = _feedPageSize;
  int _filteredCount = 0;
  String _feedSignature = '';
  List<String> _recentSearches = [];
  bool _loading = true;
  int _tab = 0;
  String _category = 'all';
  String _kindFilter = 'all'; // all | request | offer
  String _query = '';
  String _sort = 'new';
  Timer? _debounce;
  int? _radiusKm;
  bool _verifyBannerDismissed = false;
  bool _verifyBusy = false;
  UserModel _profile = UserModel(uid: '', name: '');
  final Set<String> _expiryNotified = {};
  int _unread = 0;
  Set<String> _favorites = {};
  Map<String, DateTime> _readState = {};
  final Map<String, List<MessageModel>> _threadMessages = {};
  final Map<String, StreamSubscription<List<MessageModel>>> _threadSubs = {};
  StreamSubscription<Set<String>>? _favSub;
  StreamSubscription<Map<String, DateTime>>? _readSub;
  final Map<String, String> _nameCache = {};

  String get _uid {
    if (DemoStore.instance.demoMode) return DemoStore.demoUid;
    try {
      return FirebaseAuth.instance.currentUser?.uid ?? '';
    } catch (_) {
      return '';
    }
  }

  void _subscribeRequests() {
    _reqSub?.cancel();
    _reqSub = ref.read(requestRepositoryProvider).watchRequests().listen((list) {
      if (!mounted) return;
      setState(() {
        _allRequests
          ..clear()
          ..addAll(list);
        _loading = false;
        _feedError = false;
      });
      _syncThreads();
      _consumeDeepLink(list);
      _notifyExpiredOwnListings(list);
      _notifyUpcomingEvents(list);
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        if (l10n != null) {
          LocalNotifications.sync(
            requests: list,
            uid: _uid,
            expiryTitle: l10n.notifListingExpiredTitle,
            expiryBody: l10n.notifListingExpiredBody,
            reminderTitle: l10n.notifEventReminderTitle,
            reminderBody: l10n.notifEventReminderBody,
          );
        }
      }
    }, onError: (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _feedError = true;
        });
      }
    });
  }

  void _subscribeApplications() {
    _appSub?.cancel();
    _appSub =
        ref.read(applicationRepositoryProvider).watchApplications(_uid).listen((list) {
      if (!mounted) return;
      setState(() {
        _applications
          ..clear()
          ..addAll(list);
        _appsError = false;
      });
      _syncThreads();
    }, onError: (_) {
      // Signing out revokes Firestore access while listeners are
      // closing; that expected permission error is not user-facing,
      // hence the uid guard.
      if (mounted && _uid.isNotEmpty) setState(() => _appsError = true);
    });
  }

  /// Opens the listing from a share deep link (?listing=<id>) once
  /// the feed has loaded. Unknown ids are ignored once a non-empty
  /// feed proves the listing is not there; an empty first emission
  /// (still loading) keeps the link pending for the next one.
  void _consumeDeepLink(List<RequestModel> list) {
    final id = DeepLink.pendingListingId;
    if (id == null) return;
    RequestModel? match;
    for (final r in list) {
      if (r.id == id) match = r;
    }
    if (match == null) {
      if (list.isNotEmpty) DeepLink.pendingListingId = null;
      return;
    }
    DeepLink.pendingListingId = null;
    if (match.ownerId != _uid && DemoStore.instance.isBlocked(match.ownerId)) {
      return;
    }
    final request = match;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openDetail(request);
    });
  }

  void _onFeedScroll() {
    if (!_feedScroll.hasClients) return;
    final pos = _feedScroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 600 &&
        _visibleCount < _filteredCount) {
      setState(() => _visibleCount += _feedPageSize);
    }
  }

  void _retryFeed() {
    setState(() {
      _feedError = false;
      _loading = _allRequests.isEmpty;
    });
    _subscribeRequests();
  }

  void _retryApplications() {
    setState(() => _appsError = false);
    _subscribeApplications();
  }

  @override
  void initState() {
    super.initState();
    _feedScroll.addListener(_onFeedScroll);
    _loadRecentSearches();
    _searchFocus.addListener(() {
      if (!mounted) return;
      // Leaving the field commits the typed query as a recent
      // search (typing alone would record partial queries).
      if (!_searchFocus.hasFocus) {
        _commitRecentSearch(_searchController.text);
      }
      setState(() {});
    });
    _subscribeRequests();
    _subscribeApplications();
    _notifSub = ref
        .read(notificationRepositoryProvider)
        .watchNotifications(_uid)
        .listen((list) {
      if (!mounted) return;
      setState(() => _unread = list.where((n) => !n.read).length);
    }, onError: (_) {});
    if (DemoStore.instance.demoMode) {
      _profile = DemoStore.instance.demoUser();
    }
    _storeSub = DemoStore.instance.changes.listen((_) {
      if (!mounted) return;
      setState(() {
        if (DemoStore.instance.demoMode) {
          _profile = DemoStore.instance.demoUser();
        }
      });
    });
    final personal = ref.read(personalRepositoryProvider);
    _favSub = personal.watchFavorites(_uid).listen((fav) {
      if (mounted) setState(() => _favorites = fav);
    }, onError: (_) {});
    _readSub = personal.watchReadState(_uid).listen((state) {
      if (mounted) setState(() => _readState = state);
    }, onError: (_) {});
    _loadProfile();
  }

  /// Chat threads the user can see: 1:1 per application in a chat
  /// status, group thread per group listing (deduped across the
  /// user's applications on it). Bounded: one listener per thread,
  /// messages capped at kPreviewMessageLimit; preview/unread derive
  /// from the same stream the chat screen uses.
  String? _threadKeyFor(ApplicationModel app) {
    if (!['chatting', 'active', 'completed'].contains(app.status)) {
      return null;
    }
    final req = _requestById(app.requestId);
    if (req != null && req.isGroup && app.status != 'chatting') {
      return groupThreadKey(req.id);
    }
    return appThreadKey(app.id);
  }

  void _syncThreads() {
    final wanted = <String, bool>{}; // key -> isGroup
    for (final app in _applications) {
      final key = _threadKeyFor(app);
      if (key != null) wanted[key] = key.startsWith('group_');
    }
    for (final key in _threadSubs.keys.toList()) {
      if (!wanted.containsKey(key)) {
        _threadSubs.remove(key)?.cancel();
        _threadMessages.remove(key);
      }
    }
    final repo = ref.read(messageRepositoryProvider);
    wanted.forEach((key, isGroup) {
      if (_threadSubs.containsKey(key)) return;
      final stream = isGroup
          ? repo.watchGroupMessages(key.substring(6),
              limit: kPreviewMessageLimit)
          : repo.watchMessages(key, limit: kPreviewMessageLimit);
      _threadSubs[key] = stream.listen((msgs) {
        if (!mounted) return;
        setState(() => _threadMessages[key] = msgs);
      }, onError: (_) {});
    });
  }

  int _threadUnread(String? key) {
    if (key == null) return 0;
    return unreadCount(
        _threadMessages[key] ?? const [], _uid, _readState[key]);
  }

  int get _totalUnread =>
      _threadMessages.keys.fold(0, (sum, k) => sum + _threadUnread(k));

  /// No server scheduler on the free plan, so expiry notices are
  /// generated client-side when the owner next opens the app. The
  /// deterministic dedupe id makes repeats harmless (rules deny the
  /// second write, which notify() swallows). Push delivery can hook
  /// into the same event once a sender backend exists.
  void _notifyExpiredOwnListings(List<RequestModel> list) {
    final now = DateTime.now();
    for (final r in list) {
      // Weekly-recurring offers/groups republish themselves instead
      // of expiring; applicants stay attached to the same listing.
      if (shouldAutoRepublish(r, _uid, now)) {
        final key = 'repub_${r.id}_${r.expiresAt.millisecondsSinceEpoch}';
        if (!_expiryNotified.add(key)) continue;
        ref.read(requestRepositoryProvider).updateRequest(r.copyWith(
              expiresAt: republishedExpiry(r, now),
              eventAt: nextWeeklyEvent(r.eventAt, now),
              clearEventAt: r.eventAt == null,
            ));
        ref.read(notificationRepositoryProvider).notify(
              recipientId: _uid,
              type: NotificationType.listingRepublished,
              actorId: _uid,
              listingId: r.id,
              listingTitle: r.title,
              dedupeKey: key,
            );
        continue;
      }
      if (r.ownerId != _uid || !r.isOpen || !r.isExpired) continue;
      final key = 'exp_${r.id}_${r.expiresAt.millisecondsSinceEpoch}';
      if (!_expiryNotified.add(key)) continue;
      ref.read(notificationRepositoryProvider).notify(
            recipientId: _uid,
            type: NotificationType.listingExpired,
            actorId: _uid,
            listingId: r.id,
            listingTitle: r.title,
            dedupeKey: key,
          );
      // Applicants must not be left hanging on an expired listing:
      // end open interest and tell them once (deduped).
      for (final app in _applications.where((a) =>
          a.requestId == r.id && endsOnListingClose(a.status))) {
        ref
            .read(applicationRepositoryProvider)
            .setStatus(app.id, 'not_selected');
        ref.read(notificationRepositoryProvider).notify(
              recipientId: app.applicantId,
              type: NotificationType.listingClosed,
              actorId: _uid,
              actorName: r.ownerName,
              listingId: r.id,
              listingTitle: r.title,
              applicationId: app.id,
              dedupeKey: 'closed_${app.id}_${r.expiresAt.millisecondsSinceEpoch}',
            );
      }
    }
  }

  /// Same client-side pattern as expiry: when the app opens within
  /// 24h before a group event the user organizes or joined, drop a
  /// deduped in-app reminder into their own inbox.
  void _notifyUpcomingEvents(List<RequestModel> list) {
    final now = DateTime.now();
    for (final r in list) {
      final eventAt = r.eventAt;
      if (!r.isGroup || !r.isOpen || eventAt == null) continue;
      if (r.ownerId != _uid && !r.participants.contains(_uid)) continue;
      final until = eventAt.difference(now);
      if (until.isNegative || until > const Duration(hours: 24)) continue;
      final key = 'rem_${r.id}_${eventAt.millisecondsSinceEpoch}';
      if (!_expiryNotified.add(key)) continue;
      ref.read(notificationRepositoryProvider).notify(
            recipientId: _uid,
            type: NotificationType.eventReminder,
            actorId: _uid,
            listingId: r.id,
            listingTitle: r.title,
            dedupeKey: key,
          );
    }
  }

  Future<void> _loadProfile() async {
    SafetyRepository().loadBlocks(_uid);
    try {
      final user = await ref.read(userRepositoryProvider).getUser(_uid);
      if (user != null && mounted) setState(() => _profile = user);
    } catch (_) {}
  }

  static const _recentSearchesKey = 'recent_searches_v1';

  Future<void> _loadRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_recentSearchesKey) ?? const [];
      if (mounted) {
        setState(() => _recentSearches = normalizeRecentSearches(stored));
      }
    } catch (_) {}
  }

  Future<void> _persistRecentSearches() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_recentSearchesKey, _recentSearches);
    } catch (_) {}
  }

  void _commitRecentSearch(String raw) {
    final next = addRecentSearch(_recentSearches, raw);
    if (next.length == _recentSearches.length &&
        next.every(_recentSearches.contains)) {
      // Still refresh order when an existing entry moved to front.
      if (next.isEmpty || next.first == _recentSearches.first) return;
    }
    setState(() => _recentSearches = next);
    _persistRecentSearches();
  }

  void _applyRecentSearch(String query) {
    _debounce?.cancel();
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    setState(() => _query = query.trim().toLowerCase());
    _commitRecentSearch(query);
    _searchFocus.unfocus();
  }

  void _removeRecentSearch(String query) {
    setState(() => _recentSearches =
        _recentSearches.where((e) => e != query).toList());
    _persistRecentSearches();
  }

  void _clearRecentSearches() {
    setState(() => _recentSearches = []);
    _persistRecentSearches();
  }

  bool get _filtersActive =>
      _query.isNotEmpty ||
      _kindFilter != 'all' ||
      _category != 'all' ||
      _radiusKm != null ||
      _sort != 'new';

  void _clearAllFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _kindFilter = 'all';
      _category = 'all';
      _radiusKm = null;
      _sort = 'new';
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _reqSub?.cancel();
    _appSub?.cancel();
    _storeSub.cancel();
    _notifSub.cancel();
    _favSub?.cancel();
    _readSub?.cancel();
    for (final s in _threadSubs.values) {
      s.cancel();
    }
    _searchController.dispose();
    _searchFocus.dispose();
    _feedScroll.dispose();
    super.dispose();
  }

  List<RequestModel> get _openRequests =>
      _allRequests.where((r) => r.isOpen && !r.isExpired).toList();

  List<ApplicationModel> get _myApplications =>
      _applications.where((a) => a.applicantId == _uid).toList();

  RequestModel? _requestById(String id) {
    for (final r in _allRequests) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<RequestModel> _filteredRequests() {
    final list = _openRequests.where((r) {
      if (r.ownerId != _uid && DemoStore.instance.isBlocked(r.ownerId)) {
        return false;
      }
      final matchesKind = _kindFilter == 'all' ||
          r.kind == _kindFilter ||
          (_kindFilter == 'favorites' && _favorites.contains(r.id));
      final matchesCategory =
          _category == 'all' || r.offerCategory == _category;
      final matchesQuery = _query.isEmpty ||
          r.title.toLowerCase().contains(_query) ||
          r.description.toLowerCase().contains(_query);
      final dist = _distanceKm(r);
      final matchesRadius =
          _radiusKm == null || (dist != null && dist <= _radiusKm!);
      return matchesKind && matchesCategory && matchesQuery && matchesRadius;
    }).toList();
    list.sort((a, b) => compareListings(
          a,
          b,
          _sort,
          distanceKm: _distanceKm,
          matchScore: (r) => _matchLabel(r) == null ? 0 : 1,
        ));
    return list;
  }

  double? _distanceKm(RequestModel r) {
    final plat = _profile.latitude;
    final plng = _profile.longitude;
    final rlat = r.latitude;
    final rlng = r.longitude;
    if (plat == null || plng == null || rlat == null || rlng == null) {
      return null;
    }
    return haversineKm(plat, plng, rlat, rlng);
  }

  String? _matchLabel(RequestModel r) {
    if (r.ownerId == _uid) return null;
    final l10n = AppLocalizations.of(context)!;
    if (!r.isOffer && skillsCoverCategory(_profile.skills, r.offerCategory)) {
      return l10n.matchesYourSkills;
    }
    if (r.isOffer &&
        _openRequests.any(
            (o) => o.ownerId == _uid && !o.isOffer && o.offerCategory == r.offerCategory)) {
      return l10n.matchesYourRequest;
    }
    return null;
  }

  Future<void> _interest(RequestModel request) async {
    final waitlist = request.isFull;
    final l10n = AppLocalizations.of(context)!;
    final introController = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.introTitle),
        content: TextField(
          controller: introController,
          maxLength: 280,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: l10n.introHint,
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.sendInterest)),
        ],
      ),
    );
    if (send != true || !mounted) return;
    if (!await RateLimiter.tryAcquire('applications', kApplicationLimit)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.rateLimitReached)));
      return;
    }
    try {
      await ref.read(applicationRepositoryProvider).apply(
            requestId: request.id,
            ownerId: request.ownerId,
            applicantId: _uid,
            waitlist: waitlist,
            intro: introController.text,
          );
      await ref.read(notificationRepositoryProvider).notify(
            recipientId: request.ownerId,
            type: NotificationType.applicationReceived,
            actorId: _uid,
            actorName: _profile.name.isNotEmpty
                ? _profile.name
                : (currentFirebaseUser()?.displayName ?? ''),
            listingId: request.id,
            listingTitle: request.title,
            applicationId: '${request.id}_$_uid',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(waitlist
                ? AppLocalizations.of(context)!.waitlistSnack
                : AppLocalizations.of(context)!.interestSavedSnack)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.interestFailedSnack)),
      );
    }
  }

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(
          onOpenListing: (id) {
            final request = _requestById(id);
            if (request != null) _openDetail(request);
          },
          onOpenConnections: () => setState(() => _tab = 2),
        ),
      ),
    );
  }

  Future<void> _showAddDialog() async {
    await showDialog<bool>(
      context: context,
      builder: (_) => const RequestFormDialog(),
    );
  }

  Future<void> _openDetail(RequestModel r) async {
    // Detail pops with the listing the user wants to help with,
    // which may be a "similar listing" rather than [r] itself.
    final interested = await Navigator.of(context).push<RequestModel>(
      MaterialPageRoute(builder: (_) => RequestDetailScreen(request: r)),
    );
    if (interested != null && mounted) _interest(interested);
  }

  void _openChat(ApplicationModel app) {
    final req = _requestById(app.requestId);
    if (req == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.requestNoLongerAvailable)),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(request: req, application: app),
      ),
    );
  }

  Future<void> _logout() async {
    final store = DemoStore.instance;
    final authRepo = store.demoMode ? null : ref.read(authRepositoryProvider);
    if (store.demoMode) {
      store.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
    }
    if (!mounted) return;
    // Leave Home first so its Firestore listeners are disposed before
    // auth is revoked; otherwise sign-out surfaces permission-denied
    // stream errors from queries that were valid a moment earlier.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
    try {
      await authRepo?.logout();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = AppColors.isDark(context);
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        bottom: false,
        child: _tab == 0
            ? _buildHome()
            : _tab == 1
                ? _buildMap()
                : _tab == 2
                    ? _buildConnections()
                    : _buildProfile(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: AppColors.surfaceOf(context),
        indicatorColor: AppColors.primary.withOpacity(0.16),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded, color: AppColors.primary),
            label: l10n.navMap,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _totalUnread > 0,
              label: Text('$_totalUnread'),
              child: const Icon(Icons.handshake_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _totalUnread > 0,
              label: Text('$_totalUnread'),
              child: const Icon(Icons.handshake_rounded,
                  color: AppColors.primary),
            ),
            label: l10n.navConnections,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
            label: l10n.navProfile,
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              elevation: 2,
              highlightElevation: 2,
              onPressed: _showAddDialog,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addRequest),
            )
          : null,
    );
  }

  Widget _buildHome() {
    final filtered = _filteredRequests();
    _filteredCount = filtered.length;
    // Any filter/sort change restarts the incremental reveal from
    // the first page (field reset only; no setState in build).
    final signature = '$_kindFilter|$_category|$_query|$_radiusKm|$_sort';
    if (signature != _feedSignature) {
      _feedSignature = signature;
      _visibleCount = _feedPageSize;
    }
    final visibleCount =
        _visibleCount < filtered.length ? _visibleCount : filtered.length;
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              if (_feedError) _retryFeed();
              if (DemoStore.instance.demoMode) {
                setState(() => _profile = DemoStore.instance.demoUser());
              } else {
                await _loadProfile();
              }
            },
            color: AppColors.primary,
            child: ListView(
              controller: _feedScroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
              children: [
                _buildVerifyBanner(),
                _buildSearchField(),
                _buildRecentSearches(),
                const SizedBox(height: 14),
                _buildKindFilter(),
                const SizedBox(height: 12),
                _buildCategoryChips(),
                const SizedBox(height: 10),
                _buildNearbyToggle(),
                if (_filtersActive) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _clearAllFilters,
                      icon: const Icon(Icons.filter_alt_off_rounded,
                          size: 17),
                      label: Text(
                          AppLocalizations.of(context)!.clearAllFilters),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        textStyle: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                _buildSectionTitle(filtered.length),
                const SizedBox(height: 6),
                if (_loading)
                  ...List.generate(3, (_) => const ShimmerCard())
                else if (_feedError && _allRequests.isEmpty)
                  ErrorState(onRetry: _retryFeed)
                else if (filtered.isEmpty)
                  _buildEmptyState()
                else ...[
                  ...List.generate(
                    visibleCount,
                    (i) => _animatedCard(i, filtered[i]),
                  ),
                  if (visibleCount < filtered.length)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: OutlinedButton(
                        onPressed: () =>
                            setState(() => _visibleCount += _feedPageSize),
                        child: Text(AppLocalizations.of(context)!
                            .feedShowMore(
                                filtered.length - visibleCount > _feedPageSize
                                    ? _feedPageSize
                                    : filtered.length - visibleCount)),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: DecorativePattern(opacity: 0.10)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: const Color(0xFF07231F),
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.25)),
                        ),
                        child: const Center(child: BrandMark(size: 27)),
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        'Elver',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppLocalizations.of(context)!.greeting, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(
                              AppLocalizations.of(context)!.greetingQuestion,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: _openNotifications,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.18),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white.withOpacity(0.3)),
                              ),
                              child: const Icon(Icons.notifications_rounded, color: Colors.white),
                            ),
                            if (_unread > 0)
                              Positioned(
                                right: -4,
                                top: -4,
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF5252),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$_unread',
                                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => setState(() => _tab = 3),
                        child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [
                            AppColors.amber,
                            Color(0xFFE76F2E),
                          ]),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _profile.name.isNotEmpty ? _profile.name.substring(0, 1) : 'E',
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _statPill(
                        Icons.volunteer_activism_rounded,
                        _radiusKm == null
                            ? AppLocalizations.of(context)!
                                .openRequestsCount(_filteredRequests().length)
                            : AppLocalizations.of(context)!
                                .listingsWithinKm(
                                    _filteredRequests().length, _radiusKm!),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => setState(() => _tab = 2),
                        child: _statPill(Icons.favorite_rounded,
                            '${_myApplications.length} ${AppLocalizations.of(context)!.statInterests}'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _plainHeader(String title, String subtitle) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Stack(
          children: [
            const Positioned.fill(child: DecorativePattern(opacity: 0.10)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(int count) {
    final text = AppColors.textOf(context);
    final l10n = AppLocalizations.of(context)!;
    final sortOptions = <(String, String, IconData)>[
      ('new', l10n.sortNewest, Icons.new_releases_outlined),
      ('soon', l10n.sortEndingSoon, Icons.hourglass_bottom_rounded),
      ('distance', l10n.sortDistance, Icons.near_me_outlined),
    ];
    final currentSort =
        sortOptions.firstWhere((o) => o.$1 == _sort, orElse: () => sortOptions.first);
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.activeRequests,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700, color: text),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<String>(
          tooltip: l10n.sortTooltip,
          initialValue: _sort,
          onSelected: (v) => setState(() => _sort = v),
          itemBuilder: (_) => [
            for (final o in sortOptions)
              PopupMenuItem(
                value: o.$1,
                child: Row(
                  children: [
                    Icon(o.$3,
                        size: 18,
                        color: o.$1 == _sort
                            ? AppColors.primary
                            : AppColors.mutedOf(context)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(o.$2)),
                    if (o.$1 == _sort)
                      const Icon(Icons.check_rounded,
                          size: 18, color: AppColors.primary),
                  ],
                ),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.softOf(context),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.borderOf(context)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort_rounded,
                    size: 15, color: AppColors.mutedOf(context)),
                const SizedBox(width: 5),
                Text(
                  currentSort.$2,
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOf(context)),
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_drop_down_rounded,
                    size: 17, color: AppColors.mutedOf(context)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        if (DemoStore.instance.demoMode)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              AppLocalizations.of(context)!.demoMode,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFF57C00)),
            ),
          ),
      ],
    );
  }

  Widget _buildRecentSearches() {
    if (!_searchFocus.hasFocus ||
        _query.isNotEmpty ||
        _recentSearches.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history_rounded, size: 16, color: muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.recentSearches,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: muted),
                ),
              ),
              TextButton(
                onPressed: _clearRecentSearches,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  visualDensity: VisualDensity.compact,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  textStyle: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                child: Text(l10n.clearRecentSearches),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final query in _recentSearches)
                InputChip(
                  avatar: Icon(Icons.history_rounded,
                      size: 15, color: muted),
                  label: Text(query),
                  onPressed: () => _applyRecentSearch(query),
                  onDeleted: () => _removeRecentSearch(query),
                  deleteIconColor: muted,
                  backgroundColor: AppColors.softOf(context),
                  side: BorderSide(color: AppColors.borderOf(context)),
                  labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textOf(context)),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    final muted = AppColors.mutedOf(context);
    return TextField(
      controller: _searchController,
      focusNode: _searchFocus,
      textInputAction: TextInputAction.search,
      onSubmitted: _commitRecentSearch,
      onChanged: (v) {
        _debounce?.cancel();
        _debounce = Timer(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          setState(() => _query = v.trim().toLowerCase());
        });
      },
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context)!.searchRequestsHint,
        hintStyle: TextStyle(color: muted),
        prefixIcon: Icon(Icons.search_rounded, color: muted),
        suffixIcon: _query.isNotEmpty
            ? IconButton(
                tooltip: AppLocalizations.of(context)!.clearSearch,
                icon: Icon(Icons.close_rounded, color: muted),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
              )
            : null,
      ),
    );
  }

  Widget _buildKindFilter() {
    final l10n = AppLocalizations.of(context)!;
    final options = <(String, String, IconData)>[
      ('all', l10n.categoryAll, Icons.grid_view_rounded),
      ('request', l10n.filterRequests, Icons.front_hand_rounded),
      ('offer', l10n.filterOffers, Icons.volunteer_activism_rounded),
      ('favorites', l10n.favorites, Icons.favorite_rounded),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.softOf(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((o) {
          final selected = _kindFilter == o.$1;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _kindFilter = o.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.surfaceOf(context)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(o.$3,
                        size: 16,
                        color: selected
                            ? AppColors.primary
                            : AppColors.mutedOf(context)),
                    const SizedBox(width: 5),
                    Flexible(child: Text(
                      o.$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppColors.primary
                            : AppColors.mutedOf(context),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryChips() {
    final cats = ['all', ...kCategories];
    final surface = AppColors.surfaceOf(context);
    final text = AppColors.textOf(context);
    final border = AppColors.borderOf(context);
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cats.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = cats[i];
          final selected = _category == c;
          return GestureDetector(
            onTap: () => setState(() => _category = c),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: selected ? AppColors.primary : border),
              ),
              child: Row(
                children: [
                  if (c != 'all') ...[
                    Icon(categoryStyle(c).icon, size: 16, color: selected ? Colors.white : categoryStyle(c).color),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    localizedCategory(context, c),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : text,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNearbyToggle() {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppColors.mutedOf(context);
    final loc = _profile.city.isNotEmpty
        ? _profile.city
        : _profile.locationLabel;
    Widget chip(String label, int? value) {
      final selected = _radiusKm == value;
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => setState(() => _radiusKm = value),
          selectedColor: AppColors.primary.withOpacity(0.16),
          checkmarkColor: AppColors.primary,
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primary : muted,
          ),
          backgroundColor: AppColors.softOf(context),
          side: BorderSide(color: AppColors.borderOf(context)),
          visualDensity: VisualDensity.compact,
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Icon(Icons.near_me_outlined, size: 15, color: muted),
          const SizedBox(width: 5),
          Text(
            loc.isEmpty ? l10n.radiusAll : l10n.nearMe(loc),
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: muted),
          ),
          const SizedBox(width: 10),
          chip(l10n.radiusAll, null),
          chip(l10n.radiusKm(5), 5),
          chip(l10n.radiusKm(25), 25),
          chip(l10n.radiusKm(50), 50),
          chip(l10n.radiusKm(100), 100),
        ],
      ),
    );
  }

  Widget _buildVerifyBanner() {
    if (DemoStore.instance.demoMode || _verifyBannerDismissed) {
      return const SizedBox.shrink();
    }
    final user = currentFirebaseUser();
    if (user == null || user.emailVerified) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    // Banner background is always cream, so text stays dark in
    // both themes (theme text would be white-on-cream in dark).
    const text = Color(0xFF4E342E);
    const muted = Color(0xFF6D4C41);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFCC80)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mark_email_unread_outlined,
                  color: Color(0xFFEF6C00), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l10n.verifyEmailTitle,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: text)),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.close_rounded, size: 18, color: muted),
                onPressed: () =>
                    setState(() => _verifyBannerDismissed = true),
              ),
            ],
          ),
          Text(l10n.verifyEmailBody,
              style: TextStyle(fontSize: 12.5, color: muted, height: 1.35)),
          const SizedBox(height: 10),
          Row(
            children: [
              FilledButton(
                onPressed: _verifyBusy
                    ? null
                    : () async {
                        setState(() => _verifyBusy = true);
                        try {
                          await ref
                              .read(authRepositoryProvider)
                              .sendEmailVerification();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.verifyEmailSent)));
                        } catch (_) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.verifyEmailPending)));
                        } finally {
                          if (mounted) setState(() => _verifyBusy = false);
                        }
                      },
                style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEF6C00)),
                child: Text(l10n.verifyEmailResend),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _verifyBusy
                    ? null
                    : () async {
                        setState(() => _verifyBusy = true);
                        var verified = false;
                        try {
                          verified = await ref
                              .read(authRepositoryProvider)
                              .reloadEmailVerified();
                        } catch (_) {}
                        if (!mounted) return;
                        setState(() => _verifyBusy = false);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(verified
                                ? l10n.verifyEmailDone
                                : l10n.verifyEmailPending)));
                        if (verified) _loadProfile();
                      },
                child: Text(l10n.verifyEmailCheck),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _animatedCard(int index, RequestModel r) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('${r.id}-$index'),
      tween: Tween(begin: 0, end: 1),
      // Cap the stagger so cards revealed by pagination do not
      // animate for seconds.
      duration: Duration(milliseconds: 320 + (index > 8 ? 8 : index) * 70),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - value)),
            child: child,
          ),
        );
      },
      child: RequestCard(
        request: r,
        matchLabel: _matchLabel(r),
        distanceLabel: _distanceKm(r) == null
            ? null
            : AppLocalizations.of(context)!.mapDistanceKm(
                _distanceKm(r)! < 1
                    ? '<1'
                    : _distanceKm(r)! < 10
                        ? _distanceKm(r)!.toStringAsFixed(1)
                        : _distanceKm(r)!.round().toString()),
        showInterestButton: r.ownerId != _uid,
        isFavorite: _favorites.contains(r.id),
        onFavoriteToggle: r.ownerId == _uid
            ? null
            : () => ref.read(personalRepositoryProvider).setFavorite(
                _uid, r.id, !_favorites.contains(r.id)),
        onInterest: () => _interest(r),
        onTap: () => _openDetail(r),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: EmptyState(
        icon: _kindFilter == 'favorites'
            ? Icons.favorite_border_rounded
            : Icons.volunteer_activism_rounded,
        title: _kindFilter == 'favorites'
            ? AppLocalizations.of(context)!.noFavoritesYet
            : AppLocalizations.of(context)!.noRequestsFound,
        hint: _kindFilter == 'favorites'
            ? AppLocalizations.of(context)!.noFavoritesHint
            : AppLocalizations.of(context)!.noRequestsHint,
      ),
    );
  }

  Widget _buildMap() {
    return Column(
      children: [
        _plainHeader(
          AppLocalizations.of(context)!.nearbyRequests,
          AppLocalizations.of(context)!.nearbyRequestsHint,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListingMap(
              requests: _openRequests
                  .where((r) =>
                      r.ownerId == _uid ||
                      !DemoStore.instance.isBlocked(r.ownerId))
                  .toList(),
              onTapRequest: _openDetail,
              centerLat: _profile.latitude ?? 0,
              centerLng: _profile.longitude ?? 0,
              centerLabel: _profile.countryCode.isNotEmpty
                  ? '${_profile.city}, ${_profile.countryCode}'
                  : _profile.locationLabel,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnections() {
    // Own applications plus owner-side connections that reached a
    // chat, so unread/preview cover both directions. Sorted by
    // last message activity, newest first.
    final apps = _applications
        .where((a) =>
            a.applicantId == _uid ||
            (a.ownerId == _uid &&
                ['chatting', 'active', 'completed'].contains(a.status)))
        .toList()
      ..sort((a, b) {
        final ka = _threadKeyFor(a);
        final kb = _threadKeyFor(b);
        final actA = connectionActivity(
            ka == null ? const [] : (_threadMessages[ka] ?? const []),
            a.createdAt);
        final actB = connectionActivity(
            kb == null ? const [] : (_threadMessages[kb] ?? const []),
            b.createdAt);
        return actB.compareTo(actA);
      });
    return Column(
      children: [
        _plainHeader(AppLocalizations.of(context)!.navConnections, AppLocalizations.of(context)!.connectionsSubtitle),
        Expanded(
          child: _appsError && apps.isEmpty
              ? ErrorState(onRetry: _retryApplications)
              : apps.isEmpty
              ? Center(
                  child: EmptyState(
                    icon: Icons.handshake_outlined,
                    title: AppLocalizations.of(context)!.noConnectionsYet,
                    hint: AppLocalizations.of(context)!.noConnectionsHint,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: apps.length,
                  itemBuilder: (ctx, i) => _connectionCard(apps[i]),
                ),
        ),
      ],
    );
  }

  Future<void> _withdraw(ApplicationModel app) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.withdrawConfirmTitle),
        content: Text(l10n.withdrawConfirmBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(app.status == 'active'
                  ? l10n.giveUpSpot
                  : l10n.withdrawInterest)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final req = _requestById(app.requestId);
    final wasActive = app.status == 'active';
    await ref
        .read(applicationRepositoryProvider)
        .setStatus(app.id, 'withdrawn');
    await ref.read(notificationRepositoryProvider).notify(
          recipientId: app.ownerId,
          type: NotificationType.applicantWithdrawn,
          actorId: _uid,
          actorName: _profile.name,
          listingId: app.requestId,
          listingTitle: req?.title ?? '',
          applicationId: app.id,
        );
    if (wasActive) {
      for (final w in _applications.where((a) =>
          a.requestId == app.requestId && a.status == 'waitlisted')) {
        await ref.read(notificationRepositoryProvider).notify(
              recipientId: w.applicantId,
              type: NotificationType.spotOpened,
              actorId: _uid,
              actorName: _profile.name,
              listingId: app.requestId,
              listingTitle: req?.title ?? '',
              applicationId: w.id,
            );
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.withdrawnSnack)));
  }

  String? _previewLine(ApplicationModel app) {
    final key = _threadKeyFor(app);
    if (key == null) return null;
    final last = lastMessageOf(_threadMessages[key] ?? const []);
    if (last == null) return null;
    final l10n = AppLocalizations.of(context)!;
    final who = last.senderId == _uid
        ? l10n.previewYou
        : (last.senderName.isNotEmpty ? last.senderName : null);
    return who == null ? last.text : '$who: ${last.text}';
  }

  String _relativeTime(ApplicationModel app) {
    final key = _threadKeyFor(app);
    final last = key == null
        ? null
        : lastMessageOf(_threadMessages[key] ?? const []);
    if (last == null) return '';
    final l10n = AppLocalizations.of(context)!;
    final (bucket, value) = relativeBucket(last.createdAt, DateTime.now());
    return switch (bucket) {
      'minutes' => l10n.timeMinutesAgo(value),
      'hours' => l10n.timeHoursAgo(value),
      'days' => l10n.timeDaysAgo(value),
      _ => l10n.timeNow,
    };
  }

  void _resolveApplicantName(ApplicationModel app) {
    if (app.applicantId == _uid ||
        _nameCache.containsKey(app.applicantId)) {
      return;
    }
    _nameCache[app.applicantId] = '';
    ref.read(userRepositoryProvider).getUser(app.applicantId).then((u) {
      if (u != null && mounted) {
        setState(() => _nameCache[app.applicantId] = u.name);
      }
    }).catchError((_) {});
  }

  Widget _connectionCard(ApplicationModel app) {
    _resolveApplicantName(app);
    final req = _requestById(app.requestId);
    final style = categoryStyle(req?.offerCategory ?? 'other');
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final surface = AppColors.surfaceOf(context);
    late String statusLabel;
    late Color statusColor;
    switch (app.status) {
      case 'pending':
        statusLabel = AppLocalizations.of(context)!.statusPending;
        statusColor = const Color(0xFFF57C00);
        break;
      case 'active':
        statusLabel = AppLocalizations.of(context)!.statusActive;
        statusColor = AppColors.primary;
        break;
      case 'completed':
        statusLabel = AppLocalizations.of(context)!.completed;
        statusColor = const Color(0xFF2E7D32);
        break;
      case 'rejected':
        statusLabel = AppLocalizations.of(context)!.statusRejected;
        statusColor = const Color(0xFFC62828);
        break;
      case 'waitlisted':
        statusLabel = AppLocalizations.of(context)!.waitlisted;
        statusColor = const Color(0xFF6A1B9A);
        break;
      case 'chatting':
        statusLabel = AppLocalizations.of(context)!.statusChatting;
        statusColor = const Color(0xFF00838F);
        break;
      case 'not_selected':
        statusLabel = AppLocalizations.of(context)!.statusNotSelected;
        statusColor = muted;
        break;
      case 'removed':
        statusLabel = AppLocalizations.of(context)!.notifParticipantRemovedTitle;
        statusColor = const Color(0xFFC62828);
        break;
      case 'withdrawn':
        statusLabel = AppLocalizations.of(context)!.statusWithdrawn;
        statusColor = muted;
        break;
      default:
        statusLabel = app.status;
        statusColor = muted;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: style.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(style.icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (req != null &&
                    req.ownerId != _uid &&
                    DemoStore.instance.translateMessages)
                  TranslatableText(
                    original: req.title,
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: text),
                    mutedColor: muted,
                    maxLines: 2,
                    showLoading: false,
                  )
                else
                  Text(
                    req?.title ?? AppLocalizations.of(context)!.requestFallback,
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700, color: text),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        app.applicantId == _uid
                            ? (req?.ownerName ?? '')
                            : (_nameCache[app.applicantId] ?? ''),
                        style: TextStyle(fontSize: 12, color: muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (_previewLine(app) != null) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _previewLine(app)!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: _threadUnread(_threadKeyFor(app)) > 0
                                ? text
                                : muted,
                            fontWeight:
                                _threadUnread(_threadKeyFor(app)) > 0
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _relativeTime(app),
                        style: TextStyle(fontSize: 11, color: muted),
                      ),
                      if (_threadUnread(_threadKeyFor(app)) > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE53935),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_threadUnread(_threadKeyFor(app))}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (app.status == 'chatting' ||
              app.status == 'active' ||
              app.status == 'completed')
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill)),
              ),
              onPressed: req == null
                  ? null
                  : () => (req.isGroup && app.status != 'chatting')
                      ? Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => GroupChatScreen(request: req)))
                      : _openChat(app),
              child: Text((req?.isGroup == true && app.status != 'chatting')
                  ? AppLocalizations.of(context)!.groupChat
                  : AppLocalizations.of(context)!.chat),
            )
          else if (app.status == 'pending' || app.status == 'waitlisted')
            Chip(
              avatar: const Icon(Icons.hourglass_top_rounded, size: 15),
              label: Text(
                AppLocalizations.of(context)!.waitingForAcceptance,
                style: const TextStyle(fontSize: 12),
              ),
              visualDensity: VisualDensity.compact,
            ),
            ],
          ),
          if (app.applicantId == _uid && canWithdraw(app.status))
            TextButton.icon(
              onPressed: () => _withdraw(app),
              icon: const Icon(Icons.undo_rounded, size: 16),
              label: Text(app.status == 'active'
                  ? AppLocalizations.of(context)!.giveUpSpot
                  : AppLocalizations.of(context)!.withdrawInterest),
            ),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    final rating = _profile.rating;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              shape: BoxShape.circle,
            ),
            child: Text(
              _profile.name.isNotEmpty ? _profile.name.substring(0, 1) : 'E',
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _profile.name.isEmpty ? AppLocalizations.of(context)!.userFallback : _profile.name,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: text),
          ),
          const SizedBox(height: 4),
          Text(
            _profile.email.isEmpty ? 'demo@elver.app' : _profile.email,
            style: TextStyle(fontSize: 13, color: muted),
          ),
          if (_profile.locationLabel.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_outlined, size: 14, color: muted),
                const SizedBox(width: 4),
                Text(_profile.locationLabel, style: TextStyle(fontSize: 12, color: muted)),
              ],
            ),
          ],
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const ProfileEditScreen()))
                .then((_) => _loadProfile()),
            icon: const Icon(Icons.edit_rounded, size: 18),
            label: Text(AppLocalizations.of(context)!.editProfile),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          if (_profile.emailVerified ||
              (currentFirebaseUser()?.emailVerified ?? false)) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.verified_rounded,
                    size: 15, color: AppColors.primary),
                const SizedBox(width: 5),
                Text(AppLocalizations.of(context)!.verifiedBadge,
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
              ],
            ),
          ],
          if (_profile.city.isEmpty || _profile.skills.isEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.profileCompleteTitle,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: text)),
                  const SizedBox(height: 4),
                  Text(AppLocalizations.of(context)!.profileCompleteBody,
                      style:
                          TextStyle(fontSize: 12.5, color: muted, height: 1.35)),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => Navigator.of(context)
                        .push(MaterialPageRoute(
                            builder: (_) => const ProfileEditScreen()))
                        .then((_) => _loadProfile()),
                    child: Text(
                        AppLocalizations.of(context)!.profileCompleteAction),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _profileStat('${_myApplications.length}', AppLocalizations.of(context)!.statInterests)),
              const SizedBox(width: 10),
              Expanded(child: _profileStat('${_applications.where((a) => a.status == 'completed').isNotEmpty ? _applications.where((a) => a.status == 'completed').length : _profile.helpGiven}', AppLocalizations.of(context)!.statHelps)),
              const SizedBox(width: 10),
              Expanded(
                child: StreamBuilder(
                  stream: ref
                      .read(ratingRepositoryProvider)
                      .watchRatingsFor(_uid),
                  builder: (context, snap) {
                    final list = snap.data ?? const [];
                    final avg = list.isEmpty
                        ? rating
                        : list.fold<int>(0, (s, r) => s + r.stars) /
                            list.length;
                    final label = avg > 0
                        ? '${avg.toStringAsFixed(1)}${list.isEmpty ? '' : ' (${list.length})'}'
                        : '—';
                    return _profileStat(
                        label, AppLocalizations.of(context)!.statRating);
                  },
                ),
              ),
            ],
          ),
          if (_profile.bio.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(_profile.bio,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, height: 1.45, color: muted)),
          ],
          if (_profile.skills.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final skill in _profile.skills)
                  Chip(
                    avatar: Icon(
                      categoryStyle(kSkillCategory[skill] ?? skill).icon,
                      size: 15,
                      color: categoryStyle(kSkillCategory[skill] ?? skill).color,
                    ),
                    label: Text(localizedSkill(context, skill)),
                    visualDensity: VisualDensity.compact,
                  ),
                for (final lang in _profile.languages)
                  Chip(
                    avatar: const Icon(Icons.language_rounded, size: 15),
                    label: Text(lang.toUpperCase()),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          _profileTile(Icons.badge_rounded,
              AppLocalizations.of(context)!.viewProfile, () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PublicProfileScreen(
                  uid: _uid, fallbackName: _profile.name),
            ));
          }),
          _profileTile(Icons.list_alt_rounded, AppLocalizations.of(context)!.myRequests, () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyRequestsScreen()),
            );
          }),
          _profileTile(Icons.notifications_rounded,
              AppLocalizations.of(context)!.notifications, _openNotifications),
          _profileTile(Icons.settings_rounded, AppLocalizations.of(context)!.settingsTitle, () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }),
          _profileTile(Icons.logout_rounded, AppLocalizations.of(context)!.logOut, _logout),
        ],
      ),
    );
  }

  Widget _profileStat(String value, String label) {
    final muted = AppColors.mutedOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12, color: muted)),
        ],
      ),
    );
  }

  Widget _profileTile(IconData icon, String label, VoidCallback onTap) {
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderOf(context)),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(
                AppColors.isDark(context) ? 0.22 : 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: text),
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: muted),
        onTap: onTap,
      ),
    );
  }
}