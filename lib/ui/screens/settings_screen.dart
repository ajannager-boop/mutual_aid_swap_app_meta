import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/locale_provider.dart';
import '../../core/theme/theme_provider.dart';
import '../../l10n/app_localizations.dart';
import 'login_screen.dart';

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
        title: const Text('Hesabı sil?'),
        content: const Text(
          'Tüm yerel veriler ve demo profili silinecek. Bu işlem geri alınamaz.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sil')),
        ],
      ),
    );
    if (ok != true) return;
    final store = DemoStore.instance;
    if (!store.demoMode) {
      try {
        await ref.read(authRepositoryProvider).logout();
      } catch (_) {}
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
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tamam')),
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
          _tile(
            context,
            Icons.language_rounded,
            AppLocalizations.of(context)!.language,
            languageNativeNames[ref.watch(localeProvider)?.languageCode] ??
                AppLocalizations.of(context)!.languageSystem,
            () => _pickLanguage(context, ref),
          ),
          _tile(context, Icons.privacy_tip_rounded, 'Gizlilik Politikası',
              'Verileriniz nasıl kullanılıyor?', () {
            _showInfo(
              context,
              'Gizlilik Politikası',
              'Demo modunda tüm veriler yalnızca cihazınızda (tarayıcı yerel depolaması) saklanır ve sunucuya gönderilmez.\n\nFirebase modunda veriler Google Firebase (Auth + Firestore) altyapısında saklanır. Konumunuz yalnızca semt/ilçe düzeyinde paylaşılır; kesin konumunuz kimseyle paylaşılmaz.',
            );
          }),
          _tile(context, Icons.help_outline_rounded, 'Yardım & SSS', 'Sıkça sorulan sorular', () {
            _showInfo(
              context,
              'Yardım & SSS',
              '• Nasıl istek oluştururum? Ana sayfadaki "İstek Ekle" butonunu kullan.\n• İlgileniyorum ne yapar? İsteğe bağlantı isteği gönderir; Bağlantılar sekmesinden sohbete başlayabilirsin.\n• Yardımı nasıl tamamlarım? Sohbet ekranındaki ✓ butonuyla tamamlayıp puan verebilirsin.\n• Demo modu nedir? Sunucusuz çalışan örnek veri modudur; veriler cihazında saklanır.',
            );
          }),
          _tile(context, Icons.info_outline_rounded, 'Uygulama Hakkında', 'Paylaş v1.0.0', () {
            _showInfo(
              context,
              'Paylaş',
              'Paylaş — Yardımlaşma Ağı\nSürüm 1.0.0\n\nKomşular arası yardımlaşma ve karşılıklı destek platformu. İyilik paylaştıkça çoğalır. 💚',
            );
          }),
          const SizedBox(height: 8),
          _tile(context, Icons.logout_rounded, 'Çıkış Yap', '', () => _logout(context, ref)),
          _tile(
            context,
            Icons.delete_forever_rounded,
            'Hesabımı Sil',
            'Bu işlem geri alınamaz',
            () => _deleteAccount(context, ref),
            danger: true,
          ),
        ],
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