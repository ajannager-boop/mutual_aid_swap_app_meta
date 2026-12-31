import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/user_model.dart';
import '../../core/places.dart';
import '../../core/providers.dart';
import '../../core/taxonomy.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';
import '../widgets/place_picker.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});
  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _bio = TextEditingController();
  final Set<String> _languages = {};
  Place? _place;
  final Set<String> _skills = {};
  bool _busy = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    UserModel? user;
    if (DemoStore.instance.demoMode) {
      user = DemoStore.instance.demoUser();
    } else {
      try {
        final uid = currentFirebaseUid();
        user = await ref.read(userRepositoryProvider).getUser(uid);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _name.text = user?.name ?? DemoStore.instance.profileName;
      // Email identity comes from the signed-in account in real
      // mode (never a stale/diverging profile field); demo uses
      // the demo profile value.
      _email.text = DemoStore.instance.demoMode
          ? (user?.email ?? DemoStore.instance.profileEmail)
          : (currentFirebaseUser()?.email ?? user?.email ?? '');
      _place = (user?.city.isNotEmpty ?? false)
          ? placeFromStored(
              city: user?.city,
              countryCode: user?.countryCode,
              latitude: user?.latitude,
              longitude: user?.longitude,
              label: user?.locationLabel,
            )
          : null;
      _bio.text = user?.bio ?? '';
      _languages
        ..clear()
        ..addAll(user?.languages ?? const []);
      _skills
        ..clear()
        ..addAll((user?.skills ?? const []).where(isSubSkill));
      _loaded = true;
    });
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.enterYourName)),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      if (ref.read(demoModeProvider)) {
        DemoStore.instance.saveProfile(
          name: _name.text.trim(),
          email: _email.text.trim(),
          locationLabel: _place?.areaLabel ?? '',
          countryCode: _place?.countryCode ?? '',
          city: _place?.city ?? '',
          latitude: _place?.latitude,
          longitude: _place?.longitude,
          skills: _skills.toList(),
          bio: _bio.text.trim(),
          languages: _languages.toList(),
        );
      } else {
        final uid = currentFirebaseUid();
        final existing = await ref.read(userRepositoryProvider).getUser(uid) ??
            UserModel(uid: uid, name: _name.text.trim());
        await ref.read(userRepositoryProvider).saveUser(existing.copyWith(
              uid: uid,
              name: _name.text.trim(),
              email: currentFirebaseUser()?.email ?? _email.text.trim(),
              locationLabel: _place?.areaLabel ?? '',
              countryCode: _place?.countryCode ?? '',
              city: _place?.city ?? '',
              latitude: _place?.latitude,
              longitude: _place?.longitude,
              skills: _skills.toList(),
              bio: _bio.text.trim(),
              languages: _languages.toList(),
            ));
      }
      // Drop any cached live-name resolution for this user so
      // surfaces behind this screen re-resolve the new name.
      ref.invalidate(displayNameProvider(DemoStore.instance.demoMode
          ? DemoStore.demoUid
          : currentFirebaseUid()));
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.couldNotSaveRetry)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.editProfile)),
      body: !_loaded
          ? Center(
              child: CircularProgressIndicator(
                  semanticsLabel: AppLocalizations.of(context)!.commonLoading))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.fullName,
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    // Real mode: the account email is the identity;
                    // editing a copy here only made surfaces diverge.
                    readOnly: !DemoStore.instance.demoMode,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.email,
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                      helperText: DemoStore.instance.demoMode
                          ? null
                          : AppLocalizations.of(context)!.signUpNote,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bio,
                    maxLength: 240,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.bioLabel,
                      hintText: AppLocalizations.of(context)!.bioHint,
                      counterText: '',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.languagesLabel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final lang in const [
                        ('en', 'English'),
                        ('tr', 'Türkçe'),
                        ('nl', 'Nederlands'),
                        ('de', 'Deutsch'),
                      ])
                        FilterChip(
                          label: Text(lang.$2),
                          selected: _languages.contains(lang.$1),
                          onSelected: (v) => setState(() {
                            if (v) {
                              _languages.add(lang.$1);
                            } else {
                              _languages.remove(lang.$1);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.location,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  if (_loaded)
                    PlacePicker(
                      key: ValueKey(_place?.id ?? 'none'),
                      initialPlace: _place,
                      onChanged: (p) => setState(() => _place = p),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.skillsLabel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context)!.skillsHint,
                    style: TextStyle(
                        fontSize: 12, color: Theme.of(context).hintColor),
                  ),
                  const SizedBox(height: 6),
                  for (final cat in kCategoryCodes)
                    if ((kSubSkills[cat] ?? const []).isNotEmpty)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        leading: Icon(categoryStyle(cat).icon,
                            color: categoryStyle(cat).color, size: 20),
                        title: Text(localizedCategory(context, cat),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        subtitle: _skills
                                .where((s) => kSkillCategory[s] == cat)
                                .isEmpty
                            ? null
                            : Text(_skills
                                .where((s) => kSkillCategory[s] == cat)
                                .map((s) => localizedSkill(context, s))
                                .join(', ')),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: kSubSkills[cat]!.map((s) {
                                final selected = _skills.contains(s);
                                return FilterChip(
                                  label: Text(localizedSkill(context, s)),
                                  selected: selected,
                                  onSelected: (v) => setState(() {
                                    if (v) {
                                      if (_skills.length < 12) {
                                        _skills.add(s);
                                      }
                                    } else {
                                      _skills.remove(s);
                                    }
                                  }),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _busy ? null : _save,
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text(AppLocalizations.of(context)!.commonSave),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
