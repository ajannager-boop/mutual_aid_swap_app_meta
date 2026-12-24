import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/demo/demo_store.dart';
import '../../core/models/user_model.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/category_style.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});
  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String _location = 'Kadıköy';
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
        final uid = ref.read(currentUserProvider).valueOrNull?.uid ?? '';
        user = await ref.read(userRepositoryProvider).getUser(uid);
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _name.text = user?.name ?? DemoStore.instance.profileName;
      _email.text = user?.email ?? DemoStore.instance.profileEmail;
      _location = (user != null &&
              user.locationLabel.isNotEmpty &&
              kDistricts.contains(user.locationLabel))
          ? user.locationLabel
          : 'Kadıköy';
      _skills
        ..clear()
        ..addAll(user?.skills ?? const []);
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
          locationLabel: _location,
          skills: _skills.toList(),
        );
      } else {
        final uid = ref.read(currentUserProvider).valueOrNull?.uid ?? '';
        final existing = await ref.read(userRepositoryProvider).getUser(uid) ??
            UserModel(uid: uid, name: _name.text.trim());
        await ref.read(userRepositoryProvider).saveUser(existing.copyWith(
              uid: uid,
              name: _name.text.trim(),
              email: _email.text.trim(),
              locationLabel: _location,
              skills: _skills.toList(),
            ));
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.couldNotSaveRetry)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.editProfile)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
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
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context)!.email,
                      prefixIcon: Icon(Icons.alternate_email_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.locationDistrict,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: kDistricts.contains(_location) ? _location : 'Diğer',
                    items: kDistricts
                        .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                        .toList(),
                    onChanged: (v) => setState(() => _location = v ?? _location),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.skillsLabel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: kSkillOptions.map((s) {
                      final selected = _skills.contains(s);
                      return FilterChip(
                        label: Text(localizedCategory(context, s)),
                        selected: selected,
                        onSelected: (v) => setState(() {
                          if (v) {
                            _skills.add(s);
                          } else {
                            _skills.remove(s);
                          }
                        }),
                      );
                    }).toList(),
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
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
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