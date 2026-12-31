import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';
import '../../core/listing_draft.dart';
import '../../core/listing_templates.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/community_model.dart';
import '../../core/models/request_model.dart';
import '../../core/places.dart';
import '../../core/providers.dart';
import '../../core/repositories/photo_repository.dart';
import '../../core/rate_limiter.dart';
import '../../core/taxonomy.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';
import '../widgets/place_picker.dart';

class RequestFormDialog extends ConsumerStatefulWidget {
  final RequestModel? existing;
  const RequestFormDialog({super.key, this.existing});
  @override
  ConsumerState<RequestFormDialog> createState() => _RequestFormDialogState();
}

class _RequestFormDialogState extends ConsumerState<RequestFormDialog> {
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late final TextEditingController _reward;
  late String _category;
  String _subcategory = '';
  late String _kind;
  Place? _place;
  bool _placeTouched = false;
  late int _validDays;
  bool _busy = false;
  // Up to 4 photos, first = cover. _photosTouched distinguishes
  // "user changed the set" from "existing photos not loaded yet",
  // so an edit submit never wipes photos it could not load.
  List<Uint8List> _photos = [];
  bool _photosTouched = false;
  bool _photoLoaded = false;
  int _capacity = 1;
  bool _groupActivity = false;
  DateTime? _eventStartsAt;
  // Optional community tag: only communities the poster joined.
  String _communityId = '';
  String _communityName = '';

  /// 'community' (members only, the default when posting into a
  /// community) or 'public' (general feed). Irrelevant without a
  /// community: those listings are always public.
  String _visibility = 'community';
  List<CommunityModel> _joinedCommunities = const [];
  bool _repeatWeekly = false;

  // Draft autosave (new listings only) + inline validation.
  Timer? _draftTimer;
  SharedPreferences? _prefs;
  bool _draftRestored = false;
  bool _draftChecked = false;
  bool _published = false;

  /// Listing created by a submit whose photo upload then failed;
  /// retrying reuses it instead of creating a duplicate.
  RequestModel? _createdListing;
  bool _titleTouched = false;
  bool _descTouched = false;
  bool _submitAttempted = false;

  bool get _isNew => widget.existing == null;

  /// People already selected into this listing: kind/capacity
  /// changes would strand them, so both lock until selection is
  /// removed in My Listings.
  bool get _selectionLocked => (widget.existing?.acceptedCount ?? 0) > 0;
  bool get _showTitleError =>
      (_titleTouched || _submitAttempted) && !isListingTitleValid(_title.text);
  bool get _showDescError =>
      (_descTouched || _submitAttempted) &&
      !isListingDescriptionValid(_desc.text);

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _desc = TextEditingController(text: e?.description ?? '');
    _reward = TextEditingController(text: e?.rewardNote ?? '');
    _category = e?.offerCategory ?? kCategories.first;
    _subcategory = e?.subcategory ?? '';
    _capacity = e?.capacity ?? 1;
    _groupActivity = e?.isGroup ?? false;
    _eventStartsAt = e?.eventStartsAt;
    _repeatWeekly = e?.repeatWeekly ?? false;
    _kind = e?.kind ?? 'request';
    _communityId = e?.communityId ?? '';
    _communityName = e?.communityName ?? '';
    _visibility = e?.visibility ?? 'community';
    _loadJoinedCommunities();
    // No silent default city: a new listing starts with the
    // profile city only when one is really set (demo profile, or
    // the signed-in profile loaded below); otherwise the user
    // picks explicitly and validation asks for it.
    _place = e != null
        ? (e.city.isEmpty
            ? null
            : placeFromStored(
                city: e.city,
                countryCode: e.countryCode,
                latitude: e.latitude,
                longitude: e.longitude,
                label: e.locationLabel,
              ))
        : (DemoStore.instance.demoMode &&
                DemoStore.instance.profileCity.isNotEmpty
            ? placeFromStored(
                city: DemoStore.instance.profileCity,
                countryCode: DemoStore.instance.profileCountryCode,
                latitude: DemoStore.instance.profileLatitude,
                longitude: DemoStore.instance.profileLongitude,
                label: DemoStore.instance.profileLocation,
              )
            : null);
    if (_isNew && !DemoStore.instance.demoMode) {
      _loadProfilePlace();
    }
    _validDays = defaultValidDaysFor(_kind);
    if (_isNew) {
      _restoreDraft();
      for (final c in [_title, _desc, _reward]) {
        c.addListener(_scheduleDraftSave);
      }
    }
    if (e != null) {
      final remaining = e.expiresAt.difference(DateTime.now()).inDays + 1;
      final options = validDayOptionsFor(_kind);
      _validDays =
          options.firstWhere((d) => d >= remaining, orElse: () => options.last);
    }
  }

  Future<void> _loadJoinedCommunities() async {
    try {
      final uid = DemoStore.instance.demoMode
          ? DemoStore.demoUid
          : currentFirebaseUid();
      if (uid.isEmpty) return;
      final all =
          await ref.read(communityRepositoryProvider).watchCommunities().first;
      if (!mounted) return;
      setState(() {
        _joinedCommunities = all.where((c) => c.isMember(uid)).toList();
        // Keep the stored name fresh when still a member.
        for (final c in _joinedCommunities) {
          if (c.id == _communityId) _communityName = c.name;
        }
      });
    } catch (_) {}
  }

  /// Restores an autosaved draft into a fresh form. Skipped if
  /// the user already started typing before prefs loaded, and
  /// never applied when editing an existing listing.
  /// Real mode: prefill the city from the signed-in profile (not
  /// the demo store, whose seed city is Eindhoven).
  Future<void> _loadProfilePlace() async {
    try {
      final uid = currentFirebaseUid();
      if (uid.isEmpty) return;
      final user = await ref.read(userRepositoryProvider).getUser(uid);
      if (!mounted || user == null || user.city.isEmpty) return;
      if (_place != null || _placeTouched) return;
      setState(() {
        _place = placeFromStored(
          city: user.city,
          countryCode: user.countryCode,
          latitude: user.latitude,
          longitude: user.longitude,
          label: user.locationLabel,
        );
      });
    } catch (_) {}
  }

  Future<void> _restoreDraft() async {
    _prefs = await SharedPreferences.getInstance();
    final draft = ListingDraft.decode(_prefs!.getString(kListingDraftPrefsKey));
    _draftChecked = true;
    if (draft == null || !mounted) return;
    if (_title.text.isNotEmpty ||
        _desc.text.isNotEmpty ||
        _reward.text.isNotEmpty) {
      return;
    }
    setState(() {
      _title.text = draft.title;
      _desc.text = draft.description;
      _reward.text = draft.rewardNote;
      _kind = draft.kind;
      if (kCategories.contains(draft.category)) {
        _category = draft.category;
        _subcategory =
            (kSubSkills[_category] ?? const []).contains(draft.subcategory)
                ? draft.subcategory
                : '';
      }
      _capacity = draft.capacity;
      _groupActivity = draft.groupActivity;
      _eventStartsAt = draft.eventStartsAt;
      _repeatWeekly = draft.repeatWeekly;
      _validDays = validDayOptionsFor(_kind).contains(draft.validDays)
          ? draft.validDays
          : defaultValidDaysFor(_kind);
      if (draft.city.isNotEmpty) {
        _place = placeFromStored(
          city: draft.city,
          countryCode: draft.countryCode,
          latitude: draft.latitude,
          longitude: draft.longitude,
          label: draft.city,
        );
      }
      _draftRestored = true;
    });
  }

  ListingDraft _currentDraft() => ListingDraft(
        title: _title.text,
        description: _desc.text,
        rewardNote: _reward.text,
        category: _category,
        subcategory: _subcategory,
        kind: _kind,
        capacity: _capacity,
        groupActivity: _groupActivity,
        eventStartsAt: _groupActivity ? _eventStartsAt : null,
        validDays: _validDays,
        repeatWeekly: _repeatWeekly,
        city: _place?.city ?? '',
        countryCode: _place?.countryCode ?? '',
        latitude: _place?.latitude,
        longitude: _place?.longitude,
      );

  void _scheduleDraftSave() {
    if (!_isNew || _published) return;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 600), _saveDraft);
  }

  Future<void> _saveDraft() async {
    if (!_isNew || _published) return;
    final draft = _currentDraft();
    _prefs ??= await SharedPreferences.getInstance();
    if (draft.isEmpty) {
      await _prefs!.remove(kListingDraftPrefsKey);
    } else {
      await _prefs!.setString(kListingDraftPrefsKey, draft.encode());
    }
  }

  Future<void> _clearDraft() async {
    _draftTimer?.cancel();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.remove(kListingDraftPrefsKey);
  }

  Future<void> _discardDraft() async {
    await _clearDraft();
    if (!mounted) return;
    setState(() {
      // Full reset, not just the text fields: kind/category/
      // capacity/date/photo/place return to fresh-form defaults.
      _title.clear();
      _desc.clear();
      _reward.clear();
      _kind = 'request';
      _category = kCategories.first;
      _subcategory = '';
      _capacity = 1;
      _groupActivity = false;
      _eventStartsAt = null;
      _repeatWeekly = false;
      _validDays = defaultValidDaysFor(_kind);
      _photos = [];
      _photosTouched = false;
      _createdListing = null;
      _place = (DemoStore.instance.demoMode &&
              DemoStore.instance.profileCity.isNotEmpty)
          ? placeFromStored(
              city: DemoStore.instance.profileCity,
              countryCode: DemoStore.instance.profileCountryCode,
              latitude: DemoStore.instance.profileLatitude,
              longitude: DemoStore.instance.profileLongitude,
              label: DemoStore.instance.profileLocation,
            )
          : null;
      _placeTouched = false;
      _draftRestored = false;
      _titleTouched = false;
      _descTouched = false;
      _submitAttempted = false;
    });
  }

  @override
  void dispose() {
    // Flush a pending autosave so closing the dialog mid-typing
    // keeps the draft; a published listing clears it instead.
    if (_isNew && !_published && (_draftTimer?.isActive ?? false)) {
      _draftTimer!.cancel();
      _saveDraft();
    } else {
      _draftTimer?.cancel();
    }
    _title.dispose();
    _desc.dispose();
    _reward.dispose();
    super.dispose();
  }

  Future<void> _loadExistingPhoto() async {
    final e = widget.existing;
    if (e == null || !e.hasPhoto || _photoLoaded) return;
    _photoLoaded = true;
    final photos = await ref.read(photoRepositoryProvider).getPhotos(e.id);
    if (photos.isNotEmpty && mounted && !_photosTouched) {
      setState(() => _photos = photos);
    }
  }

  Future<void> _pickPhoto() async {
    if (_photos.length >= kMaxListingPhotos) return;
    // Recompress on pick: caps size for Firestore and strips EXIF.
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 72,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (bytes.length > 300000) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.photoTooLarge)));
      return;
    }
    final total = _photos.fold(0, (sum, b) => sum + b.length) + bytes.length;
    if (total > kMaxListingPhotosBytes) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.photosTotalTooLarge)));
      return;
    }
    setState(() {
      _photos = [..._photos, bytes];
      _photosTouched = true;
    });
  }

  /// Template picker: ready-made common requests/offers. Tapping
  /// one prefills the form; the user edits before publishing.
  Future<void> _pickTemplate() async {
    final l10n = AppLocalizations.of(context)!;
    final template = await showModalBottomSheet<ListingTemplate>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.templatePickerTitle,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textOf(ctx))),
              const SizedBox(height: 4),
              Text(l10n.templatePickerHint,
                  style:
                      TextStyle(fontSize: 12.5, color: AppColors.mutedOf(ctx))),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: kListingTemplates.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) {
                    final t = kListingTemplates[i];
                    final style = categoryStyle(t.category);
                    return ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: AppColors.borderOf(ctx))),
                      tileColor: AppColors.surfaceOf(ctx),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.softOf(ctx),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(style.icon, color: style.color, size: 20),
                      ),
                      title: Text(t.title(l10n),
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        t.kind == 'offer' ? l10n.kindOffer : l10n.kindRequest,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.pop(ctx, t),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (template == null || !mounted) return;
    if (_title.text.trim().isNotEmpty || _desc.text.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.templateReplaceTitle),
          content: Text(l10n.templateReplaceBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.commonCancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.templatePickerTitle)),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    setState(() {
      _kind = template.kind;
      _category = template.category;
      _subcategory = template.subcategory;
      _title.text = template.title(l10n);
      _desc.text = template.description(l10n);
      _capacity = template.capacity;
      _groupActivity = template.groupActivity;
      _validDays = template.validDays;
      _repeatWeekly = template.repeatWeekly;
      _titleTouched = false;
      _descTouched = false;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.templateAppliedSnack)));
  }

  Future<void> _pickEventDate() async {
    final now = DateTime.now();
    final initial = _eventStartsAt ?? now.add(const Duration(days: 3));
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted) return;
    setState(() {
      _eventStartsAt = DateTime(date.year, date.month, date.day,
          time?.hour ?? initial.hour, time?.minute ?? initial.minute);
    });
    _scheduleDraftSave();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!isListingTitleValid(_title.text) ||
        !isListingDescriptionValid(_desc.text) ||
        _place == null) {
      // Inline errors under the fields say exactly what is short.
      setState(() => _submitAttempted = true);
      return;
    }
    final place = _place!;
    setState(() => _busy = true);
    final demo = ref.read(demoModeProvider);
    final store = DemoStore.instance;
    final fireUser = demo ? null : currentFirebaseUser();
    final uid = demo ? DemoStore.demoUid : (fireUser?.uid ?? '');
    final name = demo
        ? store.profileName
        : (fireUser?.displayName ?? AppLocalizations.of(context)!.userFallback);
    if (!demo && uid.isEmpty) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.signInRequired)),
      );
      return;
    }
    final repo = ref.read(requestRepositoryProvider);
    final photoRepo = ref.read(photoRepositoryProvider);
    try {
      final existing = widget.existing;
      if (existing != null) {
        if (_photosTouched) {
          if (_photos.isEmpty) {
            await photoRepo.deletePhoto(existing.id);
          } else {
            await photoRepo.setPhotos(existing.id, uid, _photos);
          }
        }
        await repo.updateRequest(existing.copyWith(
          // Preserve photos when the set was not touched (existing
          // bytes may not have loaded yet).
          photoCount: _photosTouched ? _photos.length : existing.photoCount,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          offerCategory: _category,
          subcategory: _subcategory,
          kind: _kind,
          capacity: _capacity,
          groupActivity: _groupActivity,
          eventStartsAt: _groupActivity ? _eventStartsAt : null,
          clearEventStartsAt: !_groupActivity || _eventStartsAt == null,
          repeatWeekly: _repeatWeekly && (_kind == 'offer' || _groupActivity),
          repeatDays: _validDays,
          locationLabel: place.areaLabel,
          countryCode: place.countryCode,
          city: place.city,
          latitude: place.latitude,
          longitude: place.longitude,
          rewardNote: _reward.text.trim(),
          communityId: _communityId,
          communityName: _communityId.isEmpty ? '' : _communityName,
          // Moving a listing into a community makes it
          // community-only (the posting default); moving it out
          // makes it public. Unchanged community keeps the
          // existing visibility.
          visibility: _communityId.isEmpty ? 'public' : _visibility,
          // Editing must not silently extend expiry; republish does.
          expiresAt: existing.expiresAt,
        ));
      } else {
        if (_createdListing == null &&
            !await RateLimiter.tryAcquire('listings', kListingLimit)) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.rateLimitReached)));
          return;
        }
        // Retry-safe: if a previous submit created the listing
        // but the photo upload failed, reuse that listing instead
        // of creating a duplicate.
        final created = _createdListing ??
            await repo.createRequest(
              ownerId: uid,
              ownerName: name,
              title: _title.text.trim(),
              description: _desc.text.trim(),
              offerCategory: _category,
              subcategory: _subcategory,
              kind: _kind,
              capacity: _capacity,
              groupActivity: _groupActivity,
              eventStartsAt: _groupActivity ? _eventStartsAt : null,
              repeatWeekly:
                  _repeatWeekly && (_kind == 'offer' || _groupActivity),
              validDays: _validDays,
              locationLabel: place.areaLabel,
              countryCode: place.countryCode,
              city: place.city,
              latitude: place.latitude,
              longitude: place.longitude,
              rewardNote: _reward.text.trim(),
              communityId: _communityId,
              communityName: _communityId.isEmpty ? '' : _communityName,
              visibility: _communityId.isEmpty ? 'public' : _visibility,
              ownerVerified: demo ? false : (fireUser?.emailVerified ?? false),
            );
        final reused = _createdListing != null;
        _createdListing = created;
        if (reused) {
          // Fields may have been edited between attempts; sync
          // them onto the already-created listing.
          await repo.updateRequest(created.copyWith(
            title: _title.text.trim(),
            description: _desc.text.trim(),
            offerCategory: _category,
            subcategory: _subcategory,
            kind: _kind,
            capacity: _capacity,
            groupActivity: _groupActivity,
            eventStartsAt: _groupActivity ? _eventStartsAt : null,
            clearEventStartsAt: !_groupActivity || _eventStartsAt == null,
            locationLabel: place.areaLabel,
            countryCode: place.countryCode,
            city: place.city,
            latitude: place.latitude,
            longitude: place.longitude,
            rewardNote: _reward.text.trim(),
            communityId: _communityId,
            communityName: _communityId.isEmpty ? '' : _communityName,
            visibility: _communityId.isEmpty ? 'public' : _visibility,
          ));
        }
        if (_photos.isNotEmpty) {
          try {
            await photoRepo.setPhotos(created.id, uid, _photos);
            await repo
                .updateRequest(created.copyWith(photoCount: _photos.length));
          } catch (_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.photoUploadFailedRetry)));
            return;
          }
        }
      }
      if (_isNew) {
        _published = true;
        await _clearDraft();
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(AppLocalizations.of(context)!.saveError(e.toString()))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    // Autosave hook: every state change rebuilds, so a debounced
    // save scheduled here captures text, chips and pickers alike.
    // Guarded until the restore check finished so an empty fresh
    // form cannot erase a stored draft before it is read.
    if (_isNew && _draftChecked) _scheduleDraftSave();
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppColors.surfaceOf(context),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.softOf(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEdit ? Icons.edit_rounded : Icons.add_rounded,
                        color: AppColors.primaryOf(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit
                            ? AppLocalizations.of(context)!.editListingTitle
                            : (_kind == 'offer'
                                ? AppLocalizations.of(context)!.newOfferTitle
                                : AppLocalizations.of(context)!
                                    .newRequestTitle),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip:
                          MaterialLocalizations.of(context).closeButtonTooltip,
                      onPressed: _busy ? null : () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded,
                          color: AppColors.mutedOf(context)),
                    ),
                  ],
                ),
                if (_draftRestored) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.drafts_rounded,
                            size: 17, color: AppColors.primaryOf(context)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)!.listingDraftRestored,
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textOf(context)),
                          ),
                        ),
                        TextButton(
                          onPressed: _discardDraft,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                          ),
                          child:
                              Text(AppLocalizations.of(context)!.discardDraft),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_isNew) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _pickTemplate,
                      icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                      label: Text(
                          AppLocalizations.of(context)!.templatePickerTitle),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.softOf(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      for (final option in [
                        (
                          'request',
                          AppLocalizations.of(context)!.kindRequest,
                          Icons.front_hand_rounded
                        ),
                        (
                          'offer',
                          AppLocalizations.of(context)!.kindOffer,
                          Icons.volunteer_activism_rounded
                        ),
                      ])
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: _kind == option.$1,
                            enabled: !_selectionLocked,
                            label: option.$2,
                            child: GestureDetector(
                              onTap: _selectionLocked
                                  ? null
                                  : () => setState(() {
                                        _kind = option.$1;
                                        // Unlimited is offers-only.
                                        if (_kind != 'offer' &&
                                            _capacity == 0) {
                                          _capacity = 1;
                                        }
                                        if (!validDayOptionsFor(_kind)
                                            .contains(_validDays)) {
                                          _validDays =
                                              defaultValidDaysFor(_kind);
                                        }
                                      }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                constraints:
                                    const BoxConstraints(minHeight: 44),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 11, horizontal: 6),
                                decoration: BoxDecoration(
                                  color: _kind == option.$1
                                      ? Colors.white
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(11),
                                  boxShadow: _kind == option.$1
                                      ? [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.08),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                // Flexible + centred wrap: "Ich brauche
                                // Hilfe" overflowed a half-dialog
                                // segment on narrow screens.
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(option.$3,
                                        size: 17,
                                        color: _kind == option.$1
                                            ? AppColors.primary
                                            : AppColors.mutedOf(context)),
                                    const SizedBox(width: 7),
                                    Flexible(
                                      child: Text(
                                        option.$2,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: _kind == option.$1
                                              ? AppColors.primary
                                              : AppColors.mutedOf(context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _title,
                  maxLength: 120,
                  onChanged: (_) => setState(() => _titleTouched = true),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.requestTitleLabel,
                    prefixIcon: Icon(Icons.title_rounded,
                        color: AppColors.mutedOf(context)),
                    errorText: _showTitleError
                        ? AppLocalizations.of(context)!
                            .titleTooShort(kMinListingTitleLength)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _desc,
                  maxLines: 3,
                  maxLength: 2000,
                  onChanged: (_) => setState(() => _descTouched = true),
                  decoration: InputDecoration(
                    labelText:
                        AppLocalizations.of(context)!.requestDescriptionLabel,
                    helperText:
                        AppLocalizations.of(context)!.eventDateInTextHint,
                    helperMaxLines: 2,
                    prefixIcon: Icon(Icons.notes_rounded,
                        color: AppColors.mutedOf(context)),
                    errorText: _showDescError
                        ? AppLocalizations.of(context)!
                            .descriptionTooShort(kMinListingDescriptionLength)
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _reward,
                  maxLength: 200,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.rewardNoteLabel,
                    prefixIcon: Icon(Icons.card_giftcard_rounded,
                        color: AppColors.mutedOf(context)),
                  ),
                ),
                const SizedBox(height: 12),
                Builder(builder: (ctx) {
                  _loadExistingPhoto();
                  final l10n = AppLocalizations.of(ctx)!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.photosLabel,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedOf(ctx)),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (var i = 0; i < _photos.length; i++)
                            Stack(
                              children: [
                                Semantics(
                                  button: true,
                                  label: '${l10n.photoGalleryLabel} ${i + 1}',
                                  child: GestureDetector(
                                    // Tap a photo to make it the cover
                                    // (first photo = card image).
                                    onTap: i == 0
                                        ? null
                                        : () => setState(() {
                                              final picked =
                                                  _photos.removeAt(i);
                                              _photos = [picked, ..._photos];
                                              _photosTouched = true;
                                            }),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.memory(_photos[i],
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.cover),
                                    ),
                                  ),
                                ),
                                if (i == 0)
                                  Positioned(
                                    left: 4,
                                    bottom: 4,
                                    child: Container(
                                      padding: const EdgeInsets.all(3),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.star_rounded,
                                          color: AppColors.amber, size: 14),
                                    ),
                                  ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Semantics(
                                    button: true,
                                    label: l10n.removePhoto,
                                    child: GestureDetector(
                                      onTap: () => setState(() {
                                        _photos = [..._photos]..removeAt(i);
                                        _photosTouched = true;
                                      }),
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close_rounded,
                                            color: Colors.white, size: 14),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (_photos.length < kMaxListingPhotos)
                            OutlinedButton.icon(
                              onPressed: _pickPhoto,
                              icon: const Icon(Icons.photo_library_rounded,
                                  size: 18),
                              label: Text(l10n.addPhoto),
                            ),
                        ],
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 14),
                Text(
                  AppLocalizations.of(context)!.category,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedOf(context)),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: kCategories.map((c) {
                    final style = categoryStyle(c);
                    final selected = _category == c;
                    return ChoiceChip(
                      label: Text(localizedCategory(context, c)),
                      avatar: Icon(style.icon,
                          size: 15,
                          color: selected ? Colors.white : style.color),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color:
                            selected ? Colors.white : AppColors.textOf(context),
                      ),
                      backgroundColor: AppColors.softOf(context),
                      side: BorderSide(
                          color: selected
                              ? AppColors.primary
                              : Colors.transparent),
                      onSelected: (_) => setState(() {
                        _category = c;
                        _subcategory = '';
                      }),
                    );
                  }).toList(),
                ),
                if ((kSubSkills[_category] ?? const []).isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.subCategoryLabel,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedOf(context)),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: kSubSkills[_category]!.map((s) {
                      final selected = _subcategory == s;
                      return ChoiceChip(
                        label: Text(localizedSkill(context, s)),
                        selected: selected,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppColors.textOf(context),
                        ),
                        backgroundColor: AppColors.softOf(context),
                        side: BorderSide(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent),
                        onSelected: (v) =>
                            setState(() => _subcategory = v ? s : ''),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                PlacePicker(
                  key: ValueKey('place-${_place?.id ?? 'none'}'),
                  initialPlace: _place,
                  errorText:
                      (_placeTouched || _submitAttempted) && _place == null
                          ? AppLocalizations.of(context)!.placeRequired
                          : null,
                  onChanged: (p) => setState(() {
                    _place = p;
                    _placeTouched = true;
                  }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _communityId,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.listingCommunity,
                    helperText:
                        AppLocalizations.of(context)!.listingCommunityHint,
                    helperMaxLines: 2,
                    prefixIcon: const Icon(Icons.groups_outlined),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(
                          AppLocalizations.of(context)!.listingCommunityNone),
                    ),
                    // A community the poster has since left stays
                    // selectable as-is so editing never drops the tag
                    // silently (rules grandfather an unchanged tag).
                    if (_communityId.isNotEmpty &&
                        !_joinedCommunities.any((c) => c.id == _communityId))
                      DropdownMenuItem(
                        value: _communityId,
                        child: Text(_communityName),
                      ),
                    for (final c in _joinedCommunities)
                      DropdownMenuItem(value: c.id, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() {
                    final previous = _communityId;
                    _communityId = v ?? '';
                    if (_communityId.isNotEmpty &&
                        _communityId != previous &&
                        _communityId != widget.existing?.communityId) {
                      // Posting into a (new) community defaults to
                      // community-only; the user can switch below.
                      _visibility = 'community';
                    }
                    _communityName = _joinedCommunities
                            .where((c) => c.id == _communityId)
                            .map((c) => c.name)
                            .firstOrNull ??
                        (_communityId.isEmpty ? '' : _communityName);
                  }),
                ),
                if (_communityId.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      AppLocalizations.of(context)!.listingVisibility,
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        avatar: const Icon(Icons.lock_rounded, size: 16),
                        label: Text(AppLocalizations.of(context)!
                            .visibilityCommunityOnly),
                        selected: _visibility == 'community',
                        onSelected: (_) =>
                            setState(() => _visibility = 'community'),
                      ),
                      ChoiceChip(
                        avatar: const Icon(Icons.public_rounded, size: 16),
                        label: Text(
                            AppLocalizations.of(context)!.visibilityPublic),
                        selected: _visibility == 'public',
                        onSelected: (_) =>
                            setState(() => _visibility = 'public'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _visibility == 'community'
                        ? AppLocalizations.of(context)!.visibilityCommunityHint
                        : AppLocalizations.of(context)!.visibilityPublicHint,
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: AppColors.mutedOf(context)),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _kind == 'offer'
                                ? AppLocalizations.of(context)!
                                    .capacityOfferLabel
                                : AppLocalizations.of(context)!
                                    .capacityNeedLabel,
                            style: TextStyle(
                                color: AppColors.textOf(context),
                                fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _capacity == 0
                                ? AppLocalizations.of(context)!
                                    .capacityUnlimitedHint
                                : AppLocalizations.of(context)!.capacityHint,
                            style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.mutedOf(context)),
                          ),
                        ],
                      ),
                    ),
                    if (_kind == 'offer')
                      ChoiceChip(
                        avatar:
                            const Icon(Icons.all_inclusive_rounded, size: 16),
                        label: Text(
                            AppLocalizations.of(context)!.capacityUnlimited),
                        selected: _capacity == 0,
                        onSelected: _selectionLocked
                            ? null
                            : (v) => setState(() => _capacity = v ? 0 : 1),
                      ),
                    IconButton(
                      tooltip: AppLocalizations.of(context)!.decreaseCapacity,
                      onPressed: (!_selectionLocked && _capacity > 1)
                          ? () => setState(() => _capacity--)
                          : null,
                      icon: Icon(Icons.remove_circle_outline_rounded,
                          color: AppColors.primaryOf(context)),
                    ),
                    Text(_capacity == 0 ? '∞' : '$_capacity',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textOf(context))),
                    IconButton(
                      tooltip: AppLocalizations.of(context)!.increaseCapacity,
                      onPressed: (!_selectionLocked &&
                              _capacity >= 1 &&
                              _capacity < 20)
                          ? () => setState(() => _capacity++)
                          : null,
                      icon: Icon(Icons.add_circle_outline_rounded,
                          color: AppColors.primaryOf(context)),
                    ),
                  ],
                ),
                if (_selectionLocked)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lock_outline_rounded,
                            size: 15, color: AppColors.mutedOf(context)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context)!.kindCapacityLocked,
                            style: TextStyle(
                                fontSize: 12,
                                height: 1.35,
                                color: AppColors.mutedOf(context)),
                          ),
                        ),
                      ],
                    ),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _groupActivity,
                  onChanged: _selectionLocked
                      ? null
                      : (v) => setState(() => _groupActivity = v),
                  title: Text(AppLocalizations.of(context)!.groupActivity),
                  subtitle:
                      Text(AppLocalizations.of(context)!.groupActivityHint),
                ),
                if (_groupActivity) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.isDark(context)
                          ? AppColors.primary.withOpacity(0.25)
                          : AppColors.sage.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    // Stacked: icon+texts+clear+pick button in one
                    // row squeezed the label to a sliver at 320dp.
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.event_rounded,
                                color: AppColors.primaryOf(context)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppLocalizations.of(context)!
                                        .eventDateLabel,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _eventStartsAt == null
                                        ? AppLocalizations.of(context)!
                                            .eventDatePick
                                        : '${_eventStartsAt!.day}.${_eventStartsAt!.month}.${_eventStartsAt!.year} · ${_eventStartsAt!.hour.toString().padLeft(2, '0')}:${_eventStartsAt!.minute.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                        color: AppColors.mutedOf(context)),
                                  ),
                                ],
                              ),
                            ),
                            if (_eventStartsAt != null)
                              IconButton(
                                tooltip: AppLocalizations.of(context)!
                                    .eventDateClear,
                                onPressed: () =>
                                    setState(() => _eventStartsAt = null),
                                icon: const Icon(Icons.close_rounded),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.tonal(
                            onPressed: _pickEventDate,
                            child: Text(
                                AppLocalizations.of(context)!.eventDatePick),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<int>(
                      isExpanded: true,
                      initialValue: _validDays,
                      decoration: InputDecoration(
                          labelText:
                              AppLocalizations.of(context)!.durationLabel),
                      items: validDayOptionsFor(_kind)
                          .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(AppLocalizations.of(context)!
                                  .durationDays(d))))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _validDays = v ?? _validDays),
                    ),
                  ),
                ),
                if (_kind == 'offer' || _groupActivity)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _repeatWeekly,
                    onChanged: (v) => setState(() => _repeatWeekly = v),
                    title: Text(AppLocalizations.of(context)!.repeatWeekly),
                    subtitle:
                        Text(AppLocalizations.of(context)!.repeatWeeklyHint),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busy ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(46),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(AppLocalizations.of(context)!.commonCancel),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _busy ? null : _submit,
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(46)),
                        child: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(isEdit
                                ? AppLocalizations.of(context)!.commonSave
                                : AppLocalizations.of(context)!.create),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
