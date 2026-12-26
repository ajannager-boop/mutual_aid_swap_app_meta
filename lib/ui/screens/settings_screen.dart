import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/data_export.dart';
import '../../core/demo/demo_store.dart';
import '../../core/export_download.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/locale_provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/repositories/safety_repository.dart';
import '../../l10n/app_localizations.dart';
import 'login_screen.dart';
import 'moderation_screen.dart';
import 'profile_edit_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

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
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(AppLocalizations.of(ctx)!.commonGiveUp)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(AppLocalizations.of(ctx)!.commonDelete)),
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
          content:
              Text(AppLocalizations.of(context)!.deleteAccountFailed),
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

  /// Exports the user's own data (profile, own listings, sent
  /// applications, favorites) as JSON, entirely client-side:
  /// a file download on web, the clipboard elsewhere (no file
  /// saver/share plugin in the dependency set).
  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final store = DemoStore.instance;
      final uid = store.demoMode ? DemoStore.demoUid : currentFirebaseUid();
      final profile = await ref.read(userRepositoryProvider).getUser(uid);
      final listings =
          await ref.read(requestRepositoryProvider).watchRequests().first;
      final applications = await ref
          .read(applicationRepositoryProvider)
          .watchApplications(uid)
          .first;
      final favorites =
          await ref.read(personalRepositoryProvider).watchFavorites(uid).first;
      final json = encodeDataExport(buildDataExport(
        uid: uid,
        profile: profile,
        listings: listings,
        applications: applications,
        favoriteIds: favorites,
        exportedAt: DateTime.now(),
        demoMode: store.demoMode,
      ));
      final size = formatExportSize(utf8.encode(json).length);
      final downloaded =
          kIsWeb && downloadTextFile('elver-my-data.json', json);
      if (!downloaded) {
        await Clipboard.setData(ClipboardData(text: json));
      }
      messenger.showSnackBar(SnackBar(
        content: Text(downloaded
            ? l10n.exportDataDownloaded(size)
            : l10n.exportDataCopied(size)),
      ));
    } catch (_) {
      messenger.showSnackBar(
          SnackBar(content: Text(l10n.exportDataFailed)));
    }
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
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(ctx)!.commonOk)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = AppColors.isDark(context);
    final text = AppColors.textOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.settingsTitle)),
      body: ListView(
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
          _section(context, AppLocalizations.of(context)!.settingsPreferences),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_rounded, color: AppColors.primary),
              title: Text(
                AppLocalizations.of(context)!.darkTheme,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: text),
              ),
              value: isDark,
              onChanged: (v) {
                DemoStore.instance.setThemeMode(v ? 'dark' : 'light');
                ref.read(themeModeProvider.notifier).state =
                    v ? ThemeMode.dark : ThemeMode.light;
              },
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(14),
            ),
            child: StatefulBuilder(
              builder: (context, setLocalState) => SwitchListTile(
                secondary: const Icon(Icons.translate_rounded,
                    color: AppColors.primary),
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
          _tile(
            context,
            Icons.language_rounded,
            AppLocalizations.of(context)!.language,
            languageNativeNames[ref.watch(localeProvider)?.languageCode] ??
                AppLocalizations.of(context)!.languageSystem,
            () => _pickLanguage(context, ref),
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
            future: SafetyRepository().loadBlocks(currentFirebaseUid()),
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
            future: ref
                .read(moderationRepositoryProvider)
                .isAdmin(currentFirebaseUid()),
            builder: (context, snap) {
              if (snap.data != true) return const SizedBox.shrink();
              return _tile(
                context,
                Icons.admin_panel_settings_rounded,
                AppLocalizations.of(context)!.moderation,
                AppLocalizations.of(context)!.moderationSubtitle,
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const ModerationScreen()),
                ),
              );
            },
          ),
          _tile(context, Icons.privacy_tip_rounded, AppLocalizations.of(context)!.privacyPolicy,
              AppLocalizations.of(context)!.privacySubtitle, () {
            _showInfo(
              context,
              AppLocalizations.of(context)!.privacyPolicy,
              AppLocalizations.of(context)!.privacyBody,
            );
          }),
          _tile(
            context,
            Icons.download_rounded,
            AppLocalizations.of(context)!.exportData,
            AppLocalizations.of(context)!.exportDataSubtitle,
            () => _exportData(context, ref),
          ),
          _section(context, AppLocalizations.of(context)!.settingsHelp),
          _tile(context, Icons.help_outline_rounded, AppLocalizations.of(context)!.helpFaq, AppLocalizations.of(context)!.helpFaqSubtitle, () {
            _showInfo(
              context,
              AppLocalizations.of(context)!.helpFaq,
              AppLocalizations.of(context)!.helpFaqBody,
            );
          }),
          _tile(context, Icons.info_outline_rounded, AppLocalizations.of(context)!.aboutApp, 'Elver v1.0.0', () {
            _showInfo(
              context,
              'Elver',
              AppLocalizations.of(context)!.aboutBody,
            );
          }),
          _tile(context, Icons.logout_rounded, AppLocalizations.of(context)!.logOut, '', () => _logout(context, ref)),
          _tile(
            context,
            Icons.delete_forever_rounded,
            AppLocalizations.of(context)!.deleteMyAccount,
            AppLocalizations.of(context)!.cannotBeUndone,
            () => _deleteAccount(context, ref),
            danger: true,
          ),
        ],
      ),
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
                            title: Text(e.value),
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
    const dangerColor = Color(0xFFC62828);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: Icon(icon, color: danger ? dangerColor : AppColors.primary),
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
    );
  }
}