import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants.dart';
import '../../core/listing_draft.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/request_model.dart';
import '../../core/places.dart';
import '../../core/providers.dart';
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
  late Place _place;
  late int _validDays;
  bool _busy = false;
  Uint8List? _photoBytes;
  bool _photoRemoved = false;
  bool _photoLoaded = false;
  int _capacity = 1;
  DateTime? _eventAt;
  bool _repeatWeekly = false;

  // Draft autosave (new listings only) + inline validation.
  Timer? _draftTimer;
  SharedPreferences? _prefs;
  bool _draftRestored = false;
  bool _draftChecked = false;
  bool _published = false;
  bool _titleTouched = false;
  bool _descTouched = false;
  bool _submitAttempted = false;

  bool get _isNew => widget.existing == null;
  bool get _showTitleError =>
      (_titleTouched || _submitAttempted) &&
      !isListingTitleValid(_title.text);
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
    _repeatWeekly = e?.repeatWeekly ?? false;
    _eventAt = e?.eventAt;
    _kind = e?.kind ?? 'request';
    _place = e != null
        ? placeFromStored(
            city: e.city,
            countryCode: e.countryCode,
            latitude: e.latitude,
            longitude: e.longitude,
            label: e.locationLabel,
          )
        : placeFromStored(
            city: DemoStore.instance.profileCity,
            countryCode: DemoStore.instance.profileCountryCode,
            latitude: DemoStore.instance.profileLatitude,
            longitude: DemoStore.instance.profileLongitude,
            label: DemoStore.instance.profileLocation,
          );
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
      _validDays = options.firstWhere((d) => d >= remaining,
          orElse: () => options.last);
    }
  }

  /// Restores an autosaved draft into a fresh form. Skipped if
  /// the user already started typing before prefs loaded, and
  /// never applied when editing an existing listing.
  Future<void> _restoreDraft() async {
    _prefs = await SharedPreferences.getInstance();
    final draft =
        ListingDraft.decode(_prefs!.getString(kListingDraftPrefsKey));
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
        _subcategory = (kSubSkills[_category] ?? const [])
                .contains(draft.subcategory)
            ? draft.subcategory
            : '';
      }
      _capacity = draft.capacity;
      _repeatWeekly = draft.repeatWeekly;
      _validDays = validDayOptionsFor(_kind).contains(draft.validDays)
          ? draft.validDays
          : defaultValidDaysFor(_kind);
      _eventAt = (draft.eventAt != null &&
              draft.eventAt!.isAfter(DateTime.now()))
          ? draft.eventAt
          : null;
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
        validDays: _validDays,
        repeatWeekly: _repeatWeekly,
        city: _place.city,
        countryCode: _place.countryCode,
        latitude: _place.latitude,
        longitude: _place.longitude,
        eventAt: _eventAt,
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
      _title.clear();
      _desc.clear();
      _reward.clear();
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
    final bytes = await ref.read(photoRepositoryProvider).getPhoto(e.id);
    if (bytes != null && mounted) setState(() => _photoBytes = bytes);
  }

  Future<void> _pickPhoto() async {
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
    if (bytes.length > 300000) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.photoTooLarge)));
      return;
    }
    setState(() {
      _photoBytes = bytes;
      _photoRemoved = false;
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!isListingTitleValid(_title.text) ||
        !isListingDescriptionValid(_desc.text)) {
      // Inline errors under the fields say exactly what is short.
      setState(() => _submitAttempted = true);
      return;
    }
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
        if (_photoBytes != null) {
          await photoRepo.setPhoto(existing.id, uid, _photoBytes!);
        } else if (_photoRemoved) {
          await photoRepo.deletePhoto(existing.id);
        }
        await repo.updateRequest(existing.copyWith(
          hasPhoto: _photoBytes != null,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          offerCategory: _category,
          subcategory: _subcategory,
          kind: _kind,
          capacity: _capacity,
          repeatWeekly: _repeatWeekly && (_kind == 'offer' || _capacity > 1),
          repeatDays: _validDays,
          eventAt: _capacity > 1 ? _eventAt : null,
          clearEventAt: _capacity <= 1 || _eventAt == null,
          locationLabel: _place.city,
          countryCode: _place.countryCode,
          city: _place.city,
          latitude: _place.latitude,
          longitude: _place.longitude,
          rewardNote: _reward.text.trim(),
          expiresAt: DateTime.now().add(Duration(days: _validDays)),
        ));
      } else {
        if (!await RateLimiter.tryAcquire('listings', kListingLimit)) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.rateLimitReached)));
          return;
        }
        final created = await repo.createRequest(
          ownerId: uid,
          ownerName: name,
          title: _title.text.trim(),
          description: _desc.text.trim(),
          offerCategory: _category,
          subcategory: _subcategory,
          kind: _kind,
          capacity: _capacity,
          eventAt: _capacity > 1 ? _eventAt : null,
          repeatWeekly: _repeatWeekly && (_kind == 'offer' || _capacity > 1),
          validDays: _validDays,
          locationLabel: _place.city,
          countryCode: _place.countryCode,
          city: _place.city,
          latitude: _place.latitude,
          longitude: _place.longitude,
          rewardNote: _reward.text.trim(),
          ownerVerified: demo ? true : (fireUser?.emailVerified ?? false),
        );
        if (_photoBytes != null) {
          await photoRepo.setPhoto(created.id, uid, _photoBytes!);
          await repo.updateRequest(created.copyWith(hasPhoto: true));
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
        SnackBar(content: Text(AppLocalizations.of(context)!.saveError(e.toString()))),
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
    return Dialog(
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
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isEdit ? AppLocalizations.of(context)!.editListingTitle : (_kind == 'offer' ? AppLocalizations.of(context)!.newOfferTitle : AppLocalizations.of(context)!.newRequestTitle),
                                  style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOf(context),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: AppColors.mutedOf(context)),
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
                      const Icon(Icons.drafts_rounded,
                          size: 17, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)!
                              .listingDraftRestored,
                          style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textOf(context)),
                        ),
                      ),
                      TextButton(
                        onPressed: _discardDraft,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: AppColors.primary,
                        ),
                        child: Text(
                            AppLocalizations.of(context)!.discardDraft),
                      ),
                    ],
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
                      ('request', AppLocalizations.of(context)!.kindRequest, Icons.front_hand_rounded),
                      ('offer', AppLocalizations.of(context)!.kindOffer, Icons.volunteer_activism_rounded),
                    ])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _kind = option.$1;
                            if (!validDayOptionsFor(_kind)
                                .contains(_validDays)) {
                              _validDays = defaultValidDaysFor(_kind);
                            }
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: _kind == option.$1
                                  ? Colors.white
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: _kind == option.$1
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
                                Icon(option.$3,
                                    size: 17,
                                    color: _kind == option.$1
                                        ? AppColors.primary
                                        : AppColors.mutedOf(context)),
                                const SizedBox(width: 7),
                                Text(
                                  option.$2,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _kind == option.$1
                                        ? AppColors.primary
                                        : AppColors.mutedOf(context),
                                  ),
                                ),
                              ],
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
                onChanged: (_) => setState(() => _titleTouched = true),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.requestTitleLabel,
                  prefixIcon: Icon(Icons.title_rounded, color: AppColors.mutedOf(context)),
                  errorText: _showTitleError
                      ? AppLocalizations.of(context)!
                          .titleTooShort(kMinListingTitleLength)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _desc,
                maxLines: 2,
                onChanged: (_) => setState(() => _descTouched = true),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.requestDescriptionLabel,
                  prefixIcon: Icon(Icons.notes_rounded, color: AppColors.mutedOf(context)),
                  errorText: _showDescError
                      ? AppLocalizations.of(context)!.descriptionTooShort(
                          kMinListingDescriptionLength)
                      : null,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _reward,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.rewardNoteLabel,
                  prefixIcon: Icon(Icons.card_giftcard_rounded, color: AppColors.mutedOf(context)),
                ),
              ),
              const SizedBox(height: 12),
              Builder(builder: (ctx) {
                _loadExistingPhoto();
                final l10n = AppLocalizations.of(ctx)!;
                return Row(
                  children: [
                    if (_photoBytes != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(_photoBytes!,
                            width: 64, height: 64, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 10),
                    ],
                    OutlinedButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                      label: Text(_photoBytes == null
                          ? l10n.addPhoto
                          : l10n.changePhoto),
                    ),
                    if (_photoBytes != null)
                      TextButton(
                        onPressed: () => setState(() {
                          _photoBytes = null;
                          _photoRemoved = true;
                        }),
                        child: Text(l10n.removePhoto),
                      ),
                  ],
                );
              }),
              const SizedBox(height: 14),
              Text(
                AppLocalizations.of(context)!.category,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedOf(context)),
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
                    avatar: Icon(style.icon, size: 15, color: selected ? Colors.white : style.color),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppColors.textOf(context),
                    ),
                    backgroundColor: AppColors.softOf(context),
                    side: BorderSide(color: selected ? AppColors.primary : Colors.transparent),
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
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedOf(context)),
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
                        color: selected ? Colors.white : AppColors.textOf(context),
                      ),
                      backgroundColor: AppColors.softOf(context),
                      side: BorderSide(color: selected ? AppColors.primary : Colors.transparent),
                      onSelected: (v) =>
                          setState(() => _subcategory = v ? s : ''),
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 12),
              PlacePicker(
                initialPlace: _place,
                onChanged: (p) => setState(() => _place = p),
              ),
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
                          AppLocalizations.of(context)!.capacityHint,
                                      style: TextStyle(
                              fontSize: 11.5, color: AppColors.mutedOf(context)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context)!.decreaseCapacity,
                    onPressed: _capacity > 1
                        ? () => setState(() => _capacity--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline_rounded,
                        color: AppColors.primary),
                  ),
                  Text('$_capacity',
                                  style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOf(context))),
                  IconButton(
                    tooltip: AppLocalizations.of(context)!.increaseCapacity,
                    onPressed: _capacity < 20
                        ? () => setState(() => _capacity++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline_rounded,
                        color: AppColors.primary),
                  ),
                ],
              ),
              if (_capacity > 1) ...[
                Row(
                  children: [
                    OutlinedButton.icon(
                    onPressed: () async {
                      final now = DateTime.now();
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _eventAt ?? now.add(const Duration(days: 2)),
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 180)),
                      );
                      if (date == null || !context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(
                            _eventAt ?? now.add(const Duration(days: 2))),
                      );
                      if (time == null) return;
                      setState(() => _eventAt = DateTime(date.year,
                          date.month, date.day, time.hour, time.minute));
                    },
                    icon: const Icon(Icons.event_rounded, size: 18),
                    label: Text(_eventAt == null
                        ? AppLocalizations.of(context)!.pickDateTime
                        : '${_eventAt!.day}.${_eventAt!.month}.${_eventAt!.year} ${_eventAt!.hour.toString().padLeft(2, '0')}:${_eventAt!.minute.toString().padLeft(2, '0')}'),
                    ),
                    if (_eventAt != null)
                      TextButton.icon(
                        onPressed: () => setState(() => _eventAt = null),
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        label: Text(
                            AppLocalizations.of(context)!.clearDate),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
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
              if (_kind == 'offer' || _capacity > 1)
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(AppLocalizations.of(context)!.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(isEdit ? AppLocalizations.of(context)!.commonSave : AppLocalizations.of(context)!.create),
                    ),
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