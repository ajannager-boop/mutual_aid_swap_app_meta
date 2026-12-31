import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants.dart';
import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/locale_provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/repositories/safety_repository.dart';
import '../../l10n/app_localizations.dart';
import 'login_screen.dart';
import 'feedback_screen.dart';
import 'invite_screen.dart';
import 'moderation_screen.dart';
import 'saved_searches_screen.dart';
import '../widgets/centered_content.dart';
import '../widgets/install_sheet.dart';
import '../widgets/live_name.dart';
import '../widgets/translation_status_card.dart';
import '../../core/install_prompt.dart';
import 'profile_edit_screen.dart';
import 'signup_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Futures created once, not per build (loadBlocks previously
  // refetched the block list on every rebuild).
  late final Future<void> _blocksFuture;
  late final Future<bool> _adminFuture;

  @override
  void initState() {
    super.initState();
    _blocksFuture = SafetyRepository().loadBlocks(currentFirebaseUid());
    _adminFuture =
        ref.read(moderationRepositoryProvider).isAdmin(currentFirebaseUid());
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final store = DemoStore.instance;
    if (store.demoMode) {
      store.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
    } else {
      try {
        await ref.read(authRepositoryProvider).logout();
      } catch (_) {}
    }
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(ctx)!.deleteAccountTitle),
        content: Text(
          AppLocalizations.of(ctx)!.deleteAccountBody,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(ctx)!.commonGiveUp)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(AppLocalizations.of(ctx)!.commonDelete)),
        ],
      ),
    );
    if (ok != true) return;
    final store = DemoStore.instance;
    if (!store.demoMode) {
      try {
        await ref.read(authRepositoryProvider).deleteAccount();
      } on FirebaseAuthException catch (e) {
        if (!context.mounted) return;
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.code == 'requires-recent-login'
              ? l10n.deleteNeedsRelogin
              : l10n.deleteAccountFailed),
        ));
        return;
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.deleteAccountFailed),
        ));
        return;
      }
    }
    await store.clearAll();
    ref.read(demoModeProvider.notifier).state = false;
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showInfo(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: SingleChildScrollView(
          child: Text(body, style: const TextStyle(height: 1.5)),
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(ctx)!.commonOk)),
        ],
      ),
    );
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final current = TextEditingController();
    final next = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.changePassword),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: current,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(labelText: l10n.currentPassword),
                validator: (v) =>
                    (v == null || v.isEmpty) ? l10n.enterPasswordError : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: next,
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(labelText: l10n.newPassword),
                validator: (v) =>
                    (v == null || v.length < 6) ? l10n.passwordTooShort : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(current.text, next.text);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.passwordChanged)));
    } on StateError catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.message == 'google-only'
              ? l10n.passwordChangeGoogleOnly
              : l10n.passwordChangeFailed)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.passwordChangeFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.textOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.settingsTitle)),
      body: CenteredContent(
          child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(context, AppLocalizations.of(context)!.settingsAccount),
          _tile(
            context,
            Icons.person_rounded,
            AppLocalizations.of(context)!.editProfile,
            AppLocalizations.of(context)!.skillsLabel,
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileEditScreen()),
            ),
          ),
          if (DemoStore.instance.demoMode)
            _tile(
              context,
              Icons.person_add_rounded,
              AppLocalizations.of(context)!.demoSignUpCta,
              AppLocalizations.of(context)!.demoBannerBody,
              () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SignupScreen()),
              ),
            )
          else
            _tile(
              context,
              Icons.lock_outline_rounded,
              AppLocalizations.of(context)!.changePassword,
              '',
              () => _changePassword(context, ref),
            ),
          _section(context, AppLocalizations.of(context)!.settingsPreferences),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.brightness_6_rounded,
                        color: AppColors.primaryOf(context)),
                    const SizedBox(width: 12),
                    Text(
                      AppLocalizations.of(context)!.themeLabel,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: text),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.phone_android_rounded, size: 17),
                        label: Text(AppLocalizations.of(context)!.themeSystem),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_rounded, size: 17),
                        label: Text(AppLocalizations.of(context)!.themeLight),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_rounded, size: 17),
                        label: Text(AppLocalizations.of(context)!.themeDark),
                      ),
                    ],
                    selected: {ref.watch(themeModeProvider)},
                    onSelectionChanged: (selection) {
                      final mode = selection.first;
                      DemoStore.instance.setThemeMode(switch (mode) {
                        ThemeMode.dark => 'dark',
                        ThemeMode.system => 'system',
                        ThemeMode.light => 'light',
                      });
                      ref.read(themeModeProvider.notifier).state = mode;
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Material(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: StatefulBuilder(
              builder: (context, setLocalState) => SwitchListTile(
                secondary: Icon(Icons.translate_rounded,
                    color: AppColors.primaryOf(context)),
                title: Text(
                  AppLocalizations.of(context)!.settingsTranslateMessages,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: text),
                ),
                subtitle: Text(
                  AppLocalizations.of(context)!.settingsTranslateSubtitle,
                  style: const TextStyle(fontSize: 11.5, height: 1.3),
                ),
                value: DemoStore.instance.translateMessages,
                onChanged: (v) {
                  DemoStore.instance.setTranslateMessages(v);
                  setLocalState(() {});
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          const TranslationStatusCard(),
          const SizedBox(height: 10),
          Material(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: StatefulBuilder(
              builder: (context, setLocalState) => SwitchListTile(
                secondary: Icon(Icons.notifications_active_rounded,
                    color: AppColors.primaryOf(context)),
                title: Text(
                  AppLocalizations.of(context)!.notifReminders,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: text),
                ),
                subtitle: Text(
                  AppLocalizations.of(context)!.notifRemindersSubtitle,
                  style: const TextStyle(fontSize: 11.5, height: 1.3),
                ),
                value: DemoStore.instance.remindersEnabled,
                onChanged: (v) {
                  DemoStore.instance.setRemindersEnabled(v);
                  setLocalState(() {});
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          _tile(
            context,
            Icons.language_rounded,
            AppLocalizations.of(context)!.language,
            languageNativeNames[ref.watch(localeProvider)?.languageCode] ??
                AppLocalizations.of(context)!.languageSystem,
            () => _pickLanguage(context, ref),
          ),
          const SizedBox(height: 10),
          Material(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: StatefulBuilder(
              builder: (context, setLocalState) => SwitchListTile(
                secondary: Icon(Icons.done_all_rounded,
                    color: AppColors.primaryOf(context)),
                title: Text(
                  AppLocalizations.of(context)!.settingsPresence,
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: text),
                ),
                subtitle: Text(
                  AppLocalizations.of(context)!.settingsPresenceSubtitle,
                  style: const TextStyle(fontSize: 11.5, height: 1.3),
                ),
                value: DemoStore.instance.presenceEnabled,
                onChanged: (v) {
                  DemoStore.instance.setPresenceEnabled(v);
                  setLocalState(() {});
                },
              ),
            ),
          ),
          _tile(
            context,
            Icons.bookmarks_outlined,
            AppLocalizations.of(context)!.savedSearches,
            AppLocalizations.of(context)!.savedSearchAlertsHint,
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SavedSearchesScreen()),
            ),
          ),
          _tile(
            context,
            Icons.qr_code_2_rounded,
            AppLocalizations.of(context)!.inviteFriends,
            AppLocalizations.of(context)!.inviteSubtitle,
            () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InviteScreen()),
            ),
          ),
          if (kIsWeb && !isStandalonePwa)
            _tile(
              context,
              Icons.install_mobile_rounded,
              AppLocalizations.of(context)!.installApp,
              AppLocalizations.of(context)!.installAppSubtitle,
              () => showInstallSheet(context),
            ),
          _section(
              context, AppLocalizations.of(context)!.settingsPrivacySafety),
          _tile(
            context,
            Icons.shield_outlined,
            AppLocalizations.of(context)!.safetyTipsTitle,
            '',
            () => _showInfo(
              context,
              AppLocalizations.of(context)!.safetyTipsTitle,
              AppLocalizations.of(context)!.safetyTipsBody,
            ),
          ),
          FutureBuilder<void>(
            future: _blocksFuture,
            builder: (context, _) => _tile(
              context,
              Icons.block_rounded,
              AppLocalizations.of(context)!.blockedUsers,
              DemoStore.instance.blockedUsers.isEmpty
                  ? AppLocalizations.of(context)!.noBlockedUsers
                  : '${DemoStore.instance.blockedUsers.length}',
              () => _showBlockedUsers(context, ref),
            ),
          ),
          FutureBuilder<bool>(
            future: _adminFuture,
            builder: (context, snap) {
              if (snap.data != true) return const SizedBox.shrink();
              return _tile(
                context,
                Icons.admin_panel_settings_rounded,
                AppLocalizations.of(context)!.moderation,
                AppLocalizations.of(context)!.moderationSubtitle,
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ModerationScreen()),
                ),
              );
            },
          ),
          _tile(
              context,
              Icons.privacy_tip_rounded,
              AppLocalizations.of(context)!.privacyPolicy,
              AppLocalizations.of(context)!.privacySubtitle, () {
            _showInfo(
              context,
              AppLocalizations.of(context)!.privacyPolicy,
              AppLocalizations.of(context)!.privacyBody,
            );
          }),
          _section(context, AppLocalizations.of(context)!.settingsHelp),
          _tile(
              context,
              Icons.help_outline_rounded,
              AppLocalizations.of(context)!.helpFaq,
              AppLocalizations.of(context)!.helpFaqSubtitle, () {
            _showInfo(
              context,
              AppLocalizations.of(context)!.helpFaq,
              AppLocalizations.of(context)!.helpFaqBody,
            );
          }),
          _tile(
              context,
              Icons.feedback_outlined,
              AppLocalizations.of(context)!.feedbackTitle,
              AppLocalizations.of(context)!.feedbackSettingsSubtitle, () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FeedbackScreen()),
            );
          }),
          _tile(
              context,
              Icons.info_outline_rounded,
              AppLocalizations.of(context)!.aboutApp,
              AppLocalizations.of(context)!.appVersion(kAppVersion), () {
            _showInfo(
              context,
              'Elver',
              '${AppLocalizations.of(context)!.aboutBody}\n\n${AppLocalizations.of(context)!.appVersion(kAppVersion)}',
            );
          }),
          _tile(
              context,
              Icons.logout_rounded,
              AppLocalizations.of(context)!.logOut,
              '',
              () => _logout(context, ref)),
          _tile(
            context,
            Icons.delete_forever_rounded,
            AppLocalizations.of(context)!.deleteMyAccount,
            AppLocalizations.of(context)!.cannotBeUndone,
            () => _deleteAccount(context, ref),
            danger: true,
          ),
        ],
      )),
    );
  }

  Future<void> _showBlockedUsers(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) {
          final blocked = DemoStore.instance.blockedUsers;
          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(l10n.blockedUsers),
            content: blocked.isEmpty
                ? Text(l10n.noBlockedUsers)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: blocked.entries
                        .map(
                          (e) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.person_off_outlined),
                            title: LiveNameText(uid: e.key, fallback: e.value),
                            trailing: TextButton(
                              onPressed: () async {
                                await SafetyRepository().unblockUser(
                                  blockerId: DemoStore.instance.demoMode
                                      ? DemoStore.demoUid
                                      : currentFirebaseUid(),
                                  blockedId: e.key,
                                );
                                setSt(() {});
                              },
                              child: Text(l10n.unblock),
                            ),
                          ),
                        )
                        .toList(),
                  ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(l10n.commonOk),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final current = ref.read(localeProvider)?.languageCode ?? '';
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.selectLanguage),
        children: [
          for (final code in ['', ...supportedLanguageCodes])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, code),
              child: Row(
                children: [
                  Icon(
                    code == current
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(code.isEmpty
                      ? l10n.languageSystem
                      : languageNativeNames[code]!),
                ],
              ),
            ),
        ],
      ),
    );
    if (selected == null) return;
    DemoStore.instance.setLanguageCode(selected);
    DemoStore.instance.setLanguageChosen();
    ref.read(localeProvider.notifier).state =
        selected.isEmpty ? null : Locale(selected);
  }

  Widget _section(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: AppColors.mutedOf(context),
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap, {
    bool danger = false,
  }) {
    final text = AppColors.textOf(context);
    final muted = AppColors.mutedOf(context);
    // #C62828 is AA on white but not on the dark surface.
    final dangerColor = AppColors.adaptive(
        context, const Color(0xFFC62828), const Color(0xFFFF8A80));
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          leading: Icon(icon,
              color: danger ? dangerColor : AppColors.primaryOf(context)),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: danger ? dangerColor : text,
            ),
          ),
          subtitle: subtitle.isEmpty
              ? null
              : Text(subtitle, style: TextStyle(fontSize: 12, color: muted)),
          trailing: Icon(Icons.chevron_right_rounded, color: muted),
          onTap: onTap,
        ),
      ),
    );
  }
}
